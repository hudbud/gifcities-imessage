import SwiftUI

/// Displays a scrollable masonry grid of GIF thumbnails, sized by each
/// GIF's real aspect ratio so tiles pack tightly instead of leaving
/// letterboxed whitespace around non-square GIFs.
struct GifGridView: View {
    let items: [GifItem]
    let onSelect: (GifItem) -> Void

    /// Target column width; actual column count adapts to available width.
    private let targetColumnWidth: CGFloat = 100
    private let spacing: CGFloat = 4

    var body: some View {
        ScrollView {
            MasonryLayout(targetColumnWidth: targetColumnWidth, spacing: spacing) {
                ForEach(items) { item in
                    Button {
                        onSelect(item)
                    } label: {
                        GifCell(item: item)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(spacing)
        }
    }
}

/// A single cell showing an animated GIF thumbnail at its real aspect ratio.
private struct GifCell: View {
    let item: GifItem

    /// GifCities occasionally reports degenerate width/height; clamp to a
    /// sane range so a bad value can't produce an absurdly tall/short tile.
    private var aspectRatio: CGFloat {
        let raw = CGFloat(item.width) / CGFloat(max(item.height, 1))
        return min(max(raw, 0.4), 2.5)
    }

    var body: some View {
        AnimatedGifView(url: item.gifURL)
            .aspectRatio(aspectRatio, contentMode: .fill)
            .cornerRadius(4)
            .clipped()
            // UIViewRepresentable content doesn't reliably hit-test for
            // gestures/buttons on its own — this makes the whole cell tappable.
            .contentShape(Rectangle())
    }
}
