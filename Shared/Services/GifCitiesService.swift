import Foundation
import SwiftSoup

/// Errors that GifCitiesService can throw.
enum GifCitiesError: Error, LocalizedError {
    case invalidURL
    case httpError(Int)
    case parsingFailed(String)
    case noResults

    var errorDescription: String? {
        switch self {
        case .invalidURL:            return "Could not build a valid URL."
        case .httpError(let code):   return "Server returned HTTP \(code)."
        case .parsingFailed(let m):  return "HTML parsing failed: \(m)"
        case .noResults:             return "No GIFs found."
        }
    }
}

/// One page of GifCities search results.
struct GifSearchPage: Sendable {
    let items: [GifItem]
    /// Zero-based page index this result represents.
    let page: Int
    /// Total number of pages available for the query.
    let totalPages: Int

    var hasMore: Bool { page + 1 < totalPages }
}

/// Fetches and parses GIF search results from GifCities (gifcities.org).
///
/// All methods are safe to call from any async context; internal state is
/// protected by the actor.
actor GifCitiesService {

    static let shared = GifCitiesService()

    // MARK: - Configuration

    private let baseURL = URL(string: "https://gifcities.org/search")!
    /// Results per page. Kept modest — the iMessage extension runs under a
    /// tight memory budget and every visible cell decodes an animated GIF.
    private let pageSize = 50
    /// Minimum seconds between outbound requests (simple rate limiting).
    private let minRequestInterval: TimeInterval = 0.5

    // MARK: - Internal state

    private var cache: [String: GifSearchPage] = [:]
    private var lastRequestTime: Date = .distantPast

    // MARK: - Public API

    /// Search GifCities for GIFs matching `query`.
    ///
    /// - Parameters:
    ///   - query: Keyword(s) to search for (e.g. "cat", "space").
    ///   - page:  Zero-based page index.
    /// - Returns: A `GifSearchPage` with the parsed items and pagination info.
    func search(query: String, page: Int = 0) async throws -> GifSearchPage {
        let cacheKey = "\(query.lowercased())-\(page)"
        if let cached = cache[cacheKey] {
            return cached
        }

        // Rate limiting: ensure we don't hammer the server.
        let elapsed = Date().timeIntervalSince(lastRequestTime)
        if elapsed < minRequestInterval {
            let nanoseconds = UInt64((minRequestInterval - elapsed) * 1_000_000_000)
            try await Task.sleep(nanoseconds: nanoseconds)
        }
        lastRequestTime = Date()

        let url = try buildURL(query: query, page: page)
        let html = try await fetchHTML(from: url)

        let doc: Document
        do {
            doc = try SwiftSoup.parse(html)
        } catch {
            throw GifCitiesError.parsingFailed(error.localizedDescription)
        }

        let result = GifSearchPage(
            items: try parseResults(doc),
            page: page,
            totalPages: parseTotalPages(doc)
        )
        cache[cacheKey] = result
        return result
    }

    /// Clears the in-memory result cache.
    func clearCache() {
        cache.removeAll()
    }

    // MARK: - Private helpers

    private func buildURL(query: String, page: Int) throws -> URL {
        var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "q",         value: query),
            URLQueryItem(name: "offset",    value: "\(page * pageSize)"),
            URLQueryItem(name: "page_size", value: "\(pageSize)"),
        ]
        guard let url = components.url else { throw GifCitiesError.invalidURL }
        return url
    }

    private func fetchHTML(from url: URL) async throws -> String {
        let (data, response) = try await URLSession.shared.data(from: url)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw GifCitiesError.httpError(http.statusCode)
        }
        guard let html = String(data: data, encoding: .utf8) else {
            throw GifCitiesError.parsingFailed("Response is not valid UTF-8.")
        }
        return html
    }

    /// Parse GIF items from a GifCities search result page.
    ///
    /// Expected structure:
    /// ```
    /// <div id="results">
    ///   <div class="result">
    ///     <a href="https://web.archive.org/web/.../original-url">
    ///       <img src="https://blob.gifcities.org/gifcities/HASH.gif"
    ///            width="44" height="46">
    ///     </a>
    ///   </div>
    ///   ...
    /// </div>
    /// ```
    private func parseResults(_ doc: Document) throws -> [GifItem] {
        let resultDivs = try doc.select("div.result")
        var items: [GifItem] = []
        items.reserveCapacity(resultDivs.count)

        for div in resultDivs {
            guard
                let anchor = try? div.select("a").first(),
                let img    = try? div.select("img").first()
            else { continue }

            let imgSrc   = (try? img.attr("src")) ?? ""
            let aHref    = (try? anchor.attr("href")) ?? ""
            let widthStr = (try? img.attr("width")) ?? "100"
            let heightStr = (try? img.attr("height")) ?? "100"

            guard
                !imgSrc.isEmpty,
                let gifURL = URL(string: imgSrc)
            else { continue }

            let sourceURL = aHref.isEmpty ? nil : URL(string: aHref)
            // Use the filename without extension as the stable ID.
            let id = gifURL.deletingPathExtension().lastPathComponent
            guard !id.isEmpty else { continue }

            items.append(GifItem(
                id: id,
                gifURL: gifURL,
                sourcePageURL: sourceURL,
                width: Int(widthStr) ?? 100,
                height: Int(heightStr) ?? 100
            ))
        }

        return items
    }

    /// Parses the "on page X of Y" span inside #pagination to extract the
    /// total page count. If pagination is absent, there's only 1 page.
    private func parseTotalPages(_ doc: Document) -> Int {
        guard let spans = try? doc.select("#pagination span") else { return 1 }
        for span in spans {
            let text = (try? span.text()) ?? ""
            if let total = extractTotalPages(from: text) {
                return total
            }
        }
        return 1
    }

    /// Extracts the "Y" from a string like "on page 3 of 13".
    private func extractTotalPages(from text: String) -> Int? {
        let pattern = #"on page \d+ of (\d+)"#
        guard
            let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
            let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
            let range = Range(match.range(at: 1), in: text)
        else { return nil }
        return Int(text[range])
    }
}
