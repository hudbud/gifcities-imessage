import SwiftUI

struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                Group {
                    Text("About GifCities")
                        .font(.title2.bold())

                    Text("""
                        This app lets you browse and share animated GIFs \
                        from **GifCities**, a project by the **Internet Archive** \
                        that preserves animated GIFs from the original Geocities \
                        websites.
                        """)
                }

                Divider()

                Group {
                    Text("Attribution")
                        .font(.headline)

                    Text("""
                        All GIFs displayed and sent through this app are sourced \
                        exclusively from GifCities (gifcities.org) and are hosted \
                        by the Internet Archive (archive.org).

                        GifCities is © Internet Archive. This app is an independent \
                        third-party client and is not affiliated with or endorsed by \
                        the Internet Archive.
                        """)
                }

                Divider()

                Group {
                    Text("Copyright & Responsible Use")
                        .font(.headline)

                    Text("""
                        Many GIFs in the GifCities collection were originally \
                        created by individual web authors. By using this app you \
                        agree to comply with all applicable copyright law.

                        This app does not bulk-download or mirror the GifCities \
                        collection. It fetches results on demand in response to \
                        your searches.
                        """)
                }

                Divider()

                Text("GifCities: gifcities.org")
                    .font(.footnote)
                    .foregroundColor(.secondary)

                Text("Internet Archive: archive.org")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }
}
