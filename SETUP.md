# GifCities — Setup Guide

The Xcode project is **generated** from [project.yml](project.yml) with
[XcodeGen](https://github.com/yonaskolb/XcodeGen) — no manual target wiring,
no dragging files around.

## Prerequisites

- macOS with **full Xcode 15+** installed (Command Line Tools alone are not
  enough to build iOS apps)
- Homebrew

If `xcodebuild -version` complains about the developer directory, point it at
Xcode:

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
```

## 1. Generate and open the project

```bash
brew install xcodegen
xcodegen generate
open GifCities.xcodeproj
```

That's it. The spec creates both targets (`GifCities` app + `GifCitiesMessages`
iMessage extension), gives both access to `Shared/`, adds the SwiftSoup
package, embeds the extension, and writes both Info.plists.

The generated `.xcodeproj` is gitignored — regenerate any time `project.yml`
or the file layout changes.

## 2. Bundle identifiers

Defaults are set in `project.yml`:

- App: `ai.lightsource.gifcities`
- Extension: `ai.lightsource.gifcities.MessagesExtension` (must stay prefixed
  by the app's bundle ID)

Change the `bundleIdPrefix` / `PRODUCT_BUNDLE_IDENTIFIER` values there if you
want a different scheme, then re-run `xcodegen generate`.

## 3. Run in the Simulator

1. Select the **GifCitiesMessages** scheme and an iPhone simulator.
2. Press **Run (⌘R)**. When Xcode asks which app to launch, choose **Messages**.
3. In the Simulator's Messages app, open a conversation, tap the **⊕ (apps)**
   button, and pick **GifCities** from the app drawer.
4. Verify: the default "vintage" search loads, searching works, "Load More"
   appends the next page, and tapping a GIF inserts it into the compose field.

> Actual GIF *sending* only works on a **real device** — the Simulator can
> populate the compose field but can't complete a send.

## 4. Run on a real device

1. Set your **Development Team** on both targets (Signing & Capabilities), or
   add it to `project.yml` (`DEVELOPMENT_TEAM` setting) so it survives
   regeneration.
2. Select your iPhone as the destination and run the `GifCitiesMessages`
   scheme.
3. Open Messages, pick a conversation, open the extension, tap a GIF, and send.

## Verifying the GifCities backend (no Xcode needed)

`Tools/livecheck` is a small macOS command-line harness that runs the *actual*
shared service code against the live site — search, HTML parsing, pagination,
and GIF download:

```bash
cd Tools/livecheck && swift run
```

It only needs Command Line Tools. Run it any time results look wrong to tell
"site changed its HTML" apart from an app bug. The shared sources are
symlinked in, so it always tests exactly what the app ships.

## Known assumptions

- Search endpoint: `https://gifcities.org/search?q=QUERY&offset=N&page_size=50`
  (server-rendered HTML, verified working July 2026)
- Result markup: `div.result > a > img`, GIFs hosted on `blob.gifcities.org`
- Pagination: `#pagination span` containing "on page X of Y"
- Default search term: `"vintage"` (`committedQuery` in `GifSearchView.swift`)
