import Foundation

// Exercises GifCitiesService (symlinked from Shared/) against the live site.
// Exits non-zero if any check fails, so it can gate CI or a pre-build check.

func check(_ condition: Bool, _ label: String) {
    if condition {
        print("  ✅ \(label)")
    } else {
        print("  ❌ \(label)")
        exitCode = 1
    }
}

var exitCode: Int32 = 0
let service = GifCitiesService.shared

for query in ["vintage", "cat"] {
    print("Searching \"\(query)\" (page 0)…")
    do {
        let page = try await service.search(query: query, page: 0)
        check(!page.items.isEmpty, "\(page.items.count) items parsed")
        check(page.totalPages > 1, "totalPages = \(page.totalPages)")
        check(
            page.items.allSatisfy { $0.gifURL.host?.hasSuffix("gifcities.org") == true },
            "all GIF URLs on gifcities.org"
        )

        if let first = page.items.first {
            print("  first: \(first.gifURL.absoluteString) (\(first.width)x\(first.height))")
            let (data, response) = try await URLSession.shared.data(from: first.gifURL)
            let status = (response as? HTTPURLResponse)?.statusCode ?? -1
            let isGif = data.starts(with: Array("GIF8".utf8))
            check(status == 200 && isGif, "GIF downloads (HTTP \(status), \(data.count) bytes, GIF header: \(isGif))")
        }

        print("Fetching page 1…")
        let page1 = try await service.search(query: query, page: 1)
        let page0IDs = Set(page.items.map(\.id))
        check(!page1.items.isEmpty, "page 1: \(page1.items.count) items")
        check(
            page1.items.contains { !page0IDs.contains($0.id) },
            "page 1 differs from page 0"
        )
    } catch {
        check(false, "search failed: \(error.localizedDescription)")
    }
    print()
}

print(exitCode == 0 ? "All checks passed." : "SOME CHECKS FAILED.")
exit(exitCode)
