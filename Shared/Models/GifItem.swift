import Foundation

/// A single GIF result from GifCities / Internet Archive.
struct GifItem: Identifiable, Hashable, Sendable {
    /// Derived from the last path component of the GIF URL (without extension).
    let id: String
    /// Direct URL to the .gif file hosted on blob.gifcities.org.
    let gifURL: URL
    /// Archive.org snapshot link for the original Geocities page (optional).
    let sourcePageURL: URL?
    /// Pixel width reported by the HTML img element.
    let width: Int
    /// Pixel height reported by the HTML img element.
    let height: Int
}
