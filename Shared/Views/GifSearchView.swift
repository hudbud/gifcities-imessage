import SwiftUI

/// Main view for the iMessage extension: search bar + GIF grid + footer.
struct GifSearchView: View {
    /// Called when the user taps a GIF cell. The caller is responsible for
    /// downloading and inserting the GIF into the conversation.
    let onSelect: (GifItem) -> Void

    @State private var query: String = ""
    @State private var committedQuery: String = "vintage"
    @State private var items: [GifItem] = []
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    @State private var currentPage: Int = 0
    @State private var totalPages: Int = 1
    @State private var isSending: Bool = false

    private var hasMore: Bool { currentPage + 1 < totalPages }

    var body: some View {
        VStack(spacing: 0) {
            searchBar
                .padding(.horizontal, 8)
                .padding(.vertical, 6)

            Divider()

            if let error = errorMessage {
                errorView(message: error)
            } else if isLoading && items.isEmpty {
                loadingView
            } else {
                GifGridView(items: items, onSelect: handleSelect)

                if hasMore {
                    loadMoreButton
                }
            }

            Divider()
            attributionFooter
        }
        .disabled(isSending)
        .overlay(sendingOverlay)
        .task {
            await performSearch(query: committedQuery, reset: true)
        }
    }

    // MARK: - Subviews

    private var searchBar: some View {
        HStack {
            TextField("Search GifCities…", text: $query)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
                .onSubmit { commitSearch() }

            Button("Search") { commitSearch() }
                .buttonStyle(.borderedProminent)
                .disabled(query.trimmingCharacters(in: .whitespaces).isEmpty || isLoading)
        }
    }

    private var loadingView: some View {
        VStack {
            Spacer()
            ProgressView("Loading GIFs…")
            Spacer()
        }
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundColor(.secondary)
            Text(message)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)
            Button("Retry") { commitSearch() }
            Spacer()
        }
    }

    private var loadMoreButton: some View {
        Button(action: loadMore) {
            if isLoading {
                ProgressView().frame(height: 36)
            } else {
                Text("Load More")
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
            }
        }
        .buttonStyle(.bordered)
        .padding(8)
        .disabled(isLoading)
    }

    private var attributionFooter: some View {
        Text("GIFs from GifCities (Internet Archive)")
            .font(.caption2)
            .foregroundColor(.secondary)
            .padding(.vertical, 4)
    }

    @ViewBuilder
    private var sendingOverlay: some View {
        if isSending {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .overlay(
                    VStack(spacing: 8) {
                        ProgressView()
                        Text("Sending…").font(.caption).foregroundColor(.white)
                    }
                )
        }
    }

    // MARK: - Actions

    private func commitSearch() {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        committedQuery = trimmed
        Task { await performSearch(query: trimmed, reset: true) }
    }

    private func loadMore() {
        Task { await performSearch(query: committedQuery, reset: false) }
    }

    private func handleSelect(_ item: GifItem) {
        isSending = true
        onSelect(item)
        // isSending is cleared by the caller (MessagesViewController) via the
        // resetSendingState callback — or after a short delay as fallback.
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            isSending = false
        }
    }

    /// Fetches a page of results. `reset: true` starts over from page 0.
    @MainActor
    private func performSearch(query: String, reset: Bool) async {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else { return }

        isLoading = true
        errorMessage = nil

        let page = reset ? 0 : currentPage + 1

        do {
            async let newItems  = GifCitiesService.shared.search(query: query, page: page)
            async let pages     = GifCitiesService.shared.totalPages(for: query)

            let (results, total) = try await (newItems, pages)

            if reset {
                items = results
            } else {
                items.append(contentsOf: results)
            }
            currentPage = page
            totalPages  = total
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
