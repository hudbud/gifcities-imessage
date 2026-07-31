# GifCities for iMessage

An iOS iMessage app extension for browsing and sending animated GIFs from [GifCities](https://gifcities.org) (Internet Archive) directly inside iMessage conversations.

## Features

- Browse GIFs from GifCities without leaving iMessage
- Search by keyword
- Animated GIF previews in the grid (ImageIO-based, no extra dependencies)
- Paginated results (50 GIFs per page, load more on demand)
- Tap any GIF to send it as an animated attachment in the conversation
- In-memory result caching and basic rate limiting

## Requirements

- iOS 16.0+
- Xcode 15+
- Swift 5.9+

## Project Structure

```
project.yml            XcodeGen spec — generates GifCities.xcodeproj
GifCitiesApp/          Container app (placeholder + About screen)
GifCitiesMessages/     iMessage App Extension
Shared/
  Models/              GifItem data model
  Services/            GifCitiesService — search, parsing, caching
  Views/               GifSearchView, GifGridView, AnimatedGifView (SwiftUI)
Tools/livecheck/       macOS CLI harness — tests the live service without Xcode
```

## Setup

The Xcode project is generated — no manual target wiring:

```bash
brew install xcodegen
xcodegen generate
open GifCities.xcodeproj
```

See [SETUP.md](SETUP.md) for running in the Simulator / on device, signing,
and how to verify the GifCities backend without Xcode (`Tools/livecheck`).

## Dependencies

- [SwiftSoup](https://github.com/scinfu/SwiftSoup) — HTML parsing (add via Swift Package Manager)

## Attribution

All GIFs are sourced exclusively from [GifCities](https://gifcities.org), a project by the [Internet Archive](https://archive.org) preserving animated GIFs from the original Geocities websites. This app is an independent third-party client and is not affiliated with or endorsed by the Internet Archive.

Users are responsible for complying with applicable copyright law when sharing GIFs.
