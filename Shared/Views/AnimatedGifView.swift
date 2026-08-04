import SwiftUI

#if canImport(UIKit)
import UIKit
import ImageIO

/// Downloads and displays an animated GIF.
///
/// SwiftUI's `AsyncImage` renders only the first frame of a GIF, so this view
/// decodes all frames with ImageIO and plays them in a `UIImageView`.
struct AnimatedGifView: View {
    let url: URL

    @State private var image: UIImage?
    @State private var failed = false

    var body: some View {
        ZStack {
            if let image {
                GifImageView(image: image)
            } else {
                Color.gray.opacity(0.2)
                    .overlay {
                        if failed {
                            Image(systemName: "photo").foregroundColor(.secondary)
                        } else {
                            ProgressView().scaleEffect(0.6)
                        }
                    }
            }
        }
        .task(id: url) {
            guard image == nil else { return }
            do {
                image = try await GifLoader.shared.load(url)
            } catch {
                failed = true
            }
        }
    }
}

/// Hosts a `UIImageView` so animated `UIImage`s actually animate.
private struct GifImageView: UIViewRepresentable {
    let image: UIImage

    func makeUIView(context: Context) -> UIImageView {
        let view = UIImageView()
        view.contentMode = .scaleAspectFit
        view.clipsToBounds = true
        // Let SwiftUI dictate the size instead of the image's intrinsic size.
        view.setContentHuggingPriority(.defaultLow, for: .horizontal)
        view.setContentHuggingPriority(.defaultLow, for: .vertical)
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        view.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        return view
    }

    func updateUIView(_ uiView: UIImageView, context: Context) {
        uiView.image = image
    }
}

/// Downloads GIF data and decodes it into an animated `UIImage`,
/// with an in-memory cache keyed by URL.
actor GifLoader {
    static let shared = GifLoader()

    private let cache = NSCache<NSURL, UIImage>()
    private var inFlight: [URL: Task<UIImage, Error>] = [:]

    /// Upper bound on decoded frames per GIF to keep extension memory in check.
    private static let maxFrames = 120

    init() {
        cache.countLimit = 150
    }

    func load(_ url: URL) async throws -> UIImage {
        if let cached = cache.object(forKey: url as NSURL) {
            return cached
        }
        // Coalesce concurrent requests for the same URL.
        if let task = inFlight[url] {
            return try await task.value
        }

        let task = Task<UIImage, Error> {
            let (data, response) = try await URLSession.shared.data(from: url)
            if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                throw URLError(.badServerResponse)
            }
            guard let image = Self.decodeGIF(data) else {
                throw URLError(.cannotDecodeContentData)
            }
            return image
        }
        inFlight[url] = task
        defer { inFlight[url] = nil }

        let image = try await task.value
        cache.setObject(image, forKey: url as NSURL)
        return image
    }

    /// Decodes GIF data into an animated `UIImage` (or a static one for
    /// single-frame files).
    private static func decodeGIF(_ data: Data) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            return nil
        }
        let frameCount = min(CGImageSourceGetCount(source), maxFrames)
        guard frameCount > 0 else { return nil }

        if frameCount == 1 {
            guard let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }
            return UIImage(cgImage: cgImage)
        }

        var frames: [UIImage] = []
        frames.reserveCapacity(frameCount)
        var duration: TimeInterval = 0

        for index in 0..<frameCount {
            guard let cgImage = CGImageSourceCreateImageAtIndex(source, index, nil) else { continue }
            frames.append(UIImage(cgImage: cgImage))
            duration += frameDelay(source, at: index)
        }

        guard !frames.isEmpty else { return nil }
        return UIImage.animatedImage(with: frames, duration: max(duration, 0.1))
    }

    /// Per-frame delay, following the browser convention of flooring
    /// tiny/zero delays to 0.1s.
    private static func frameDelay(_ source: CGImageSource, at index: Int) -> TimeInterval {
        guard
            let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [CFString: Any],
            let gifProperties = properties[kCGImagePropertyGIFDictionary] as? [CFString: Any]
        else { return 0.1 }

        let unclamped = gifProperties[kCGImagePropertyGIFUnclampedDelayTime] as? TimeInterval
        let clamped   = gifProperties[kCGImagePropertyGIFDelayTime] as? TimeInterval
        let delay = unclamped ?? clamped ?? 0.1
        return delay < 0.02 ? 0.1 : delay
    }
}
#endif
