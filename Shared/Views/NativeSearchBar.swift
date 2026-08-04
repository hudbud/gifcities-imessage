import SwiftUI
import UIKit

/// A direct `UISearchBar` wrapper — genuinely native chrome, without the
/// navigation-bar/title-bar overhead that SwiftUI's `.searchable()` needs.
struct NativeSearchBar: UIViewRepresentable {
    @Binding var text: String
    var placeholder: String
    var onSearchButtonTapped: () -> Void = {}

    func makeUIView(context: Context) -> UISearchBar {
        let bar = UISearchBar()
        bar.delegate = context.coordinator
        bar.placeholder = placeholder
        bar.searchBarStyle = .minimal
        bar.autocapitalizationType = .none
        bar.autocorrectionType = .no
        bar.returnKeyType = .search
        bar.setContentHuggingPriority(.defaultLow, for: .horizontal)
        return bar
    }

    func updateUIView(_ uiView: UISearchBar, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UISearchBarDelegate {
        let parent: NativeSearchBar
        init(_ parent: NativeSearchBar) { self.parent = parent }

        func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
            parent.text = searchText
        }

        func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
            searchBar.resignFirstResponder()
            parent.onSearchButtonTapped()
        }
    }
}
