import UIKit
import Messages
import SwiftUI

/// The principal class for the GifCities iMessage App Extension.
///
/// Hosts a SwiftUI `GifSearchView` and bridges the Messages framework's
/// conversation API with SwiftUI callbacks.
class MessagesViewController: MSMessagesAppViewController {

    // MARK: - Properties

    private var hostingController: UIHostingController<GifSearchView>?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        embedGifSearchView()
    }

    // MARK: - MSMessagesAppViewController overrides

    override func willBecomeActive(with conversation: MSConversation) {
        super.willBecomeActive(with: conversation)
        // Request expanded presentation so the search bar is accessible.
        if presentationStyle == .compact {
            requestPresentationStyle(.expanded)
        }
    }

    override func willTransition(to presentationStyle: MSMessagesAppPresentationStyle) {
        super.willTransition(to: presentationStyle)
        // Animate any layout changes alongside the transition.
        UIView.animate(withDuration: 0.25) {
            self.view.layoutIfNeeded()
        }
    }

    // MARK: - Private helpers

    private func embedGifSearchView() {
        let searchView = GifSearchView { [weak self] item in
            await self?.sendGif(item)
        }

        let hc = UIHostingController(rootView: searchView)
        hostingController = hc

        addChild(hc)
        hc.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hc.view)

        NSLayoutConstraint.activate([
            hc.view.topAnchor.constraint(equalTo: view.topAnchor),
            hc.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hc.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hc.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        hc.didMove(toParent: self)
    }

    /// Downloads the selected GIF and inserts it into the active conversation.
    /// Returns once the attachment has been inserted (or on failure), so the
    /// caller can clear its "Sending…" state.
    private func sendGif(_ item: GifItem) async {
        guard let conversation = activeConversation else {
            print("[GifCities] No active conversation.")
            return
        }

        do {
            let fileURL = try await downloadGIF(item)
            defer { try? FileManager.default.removeItem(at: fileURL) }

            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                conversation.insertAttachment(fileURL, withAlternateFilename: "\(item.id).gif") { error in
                    if let error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume()
                    }
                }
            }
        } catch {
            print("[GifCities] Failed to send GIF: \(error)")
        }
    }

    /// Downloads a GIF to the temporary directory and returns the file URL.
    private func downloadGIF(_ item: GifItem) async throws -> URL {
        let (data, response) = try await URLSession.shared.data(from: item.gifURL)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw URLError(.badServerResponse)
        }
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(item.id).gif")
        try data.write(to: fileURL, options: .atomic)
        return fileURL
    }
}
