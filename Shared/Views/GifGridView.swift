import SwiftUI

/// Displays a scrollable grid of GIF thumbnails.
struct GifGridView: View {
    let items: [GifItem]
    let onSelect: (GifItem) -> Void

    private let columns = [GridItem(.adaptive(minimum: 80, maximum: 160))]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(items) { item in
                    GifCell(item: item)
                        .onTapGesture { onSelect(item) }
                }
            }
            .padding(4)
        }
    }
}

/// A single cell showing an animated GIF thumbnail.
private struct GifCell: View {
    let item: GifItem

    var body: some View {
        AnimatedGifView(url: item.gifURL)
            .frame(minWidth: 80, minHeight: 60)
            .cornerRadius(4)
            .clipped()
    }
}
