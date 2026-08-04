import SwiftUI

/// A simple waterfall/masonry layout: each subview keeps its natural
/// (column-width-constrained) height, and is placed into whichever column
/// is currently shortest — unlike a uniform grid, no space is wasted
/// letterboxing GIFs that aren't square. Column count adapts to the
/// proposed width so the caller doesn't need a separate measuring pass.
struct MasonryLayout: Layout {
    var targetColumnWidth: CGFloat
    var spacing: CGFloat = 4

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let width = proposal.width, width > 0 else { return .zero }
        let columns = columnCount(for: width)
        let columnWidth = self.columnWidth(for: width, columns: columns)
        var columnHeights = [CGFloat](repeating: 0, count: columns)

        for subview in subviews {
            let height = subview.sizeThatFits(ProposedViewSize(width: columnWidth, height: nil)).height
            let shortest = shortestColumn(columnHeights)
            columnHeights[shortest] += height + spacing
        }

        return CGSize(width: width, height: max(0, (columnHeights.max() ?? 0) - spacing))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard bounds.width > 0 else { return }
        let columns = columnCount(for: bounds.width)
        let columnWidth = self.columnWidth(for: bounds.width, columns: columns)
        var columnHeights = [CGFloat](repeating: 0, count: columns)

        for subview in subviews {
            let height = subview.sizeThatFits(ProposedViewSize(width: columnWidth, height: nil)).height
            let column = shortestColumn(columnHeights)
            let x = bounds.minX + CGFloat(column) * (columnWidth + spacing)
            let y = bounds.minY + columnHeights[column]
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(width: columnWidth, height: height))
            columnHeights[column] += height + spacing
        }
    }

    private func columnCount(for width: CGFloat) -> Int {
        max(2, Int(width / targetColumnWidth))
    }

    private func columnWidth(for totalWidth: CGFloat, columns: Int) -> CGFloat {
        (totalWidth - spacing * CGFloat(columns - 1)) / CGFloat(columns)
    }

    private func shortestColumn(_ heights: [CGFloat]) -> Int {
        heights.indices.min(by: { heights[$0] < heights[$1] }) ?? 0
    }
}
