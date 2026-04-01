import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "message.badge.filled.fill")
                    .font(.system(size: 64))
                    .foregroundColor(.accentColor)

                Text("GifCities")
                    .font(.largeTitle.bold())

                Text("Open a Messages conversation and tap the\napp drawer icon (⊕) to use GifCities.")
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)

                NavigationLink("About & Attribution") {
                    AboutView()
                }
                .buttonStyle(.bordered)
            }
            .padding()
            .navigationTitle("GifCities")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
