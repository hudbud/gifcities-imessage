# GifCities for iMessage

An iOS iMessage app extension for browsing and sending animated GIFs from [GifCities](https://gifcities.org) (Internet Archive) directly inside iMessage conversations.

## Features

- Browse GIFs from GifCities without leaving iMessage
- Search by keyword
- Paginated results (200 GIFs per page, load more on demand)
- Tap any GIF to send it as an animated attachment in the conversation
- In-memory result caching and basic rate limiting

## Requirements

- iOS 16.0+
- Xcode 15+
- Swift 5.9+

## Project Structure

```
GifCitiesApp/          Container app (placeholder + About screen)
GifCitiesMessages/     iMessage App Extension
Shared/
  Models/              GifItem data model
  Services/            GifCitiesService — search, parsing, caching
  Views/               GifSearchView, GifGridView (SwiftUI)
```

## Setup

See [SETUP.md](SETUP.md) for the full step-by-step Xcode setup guide, including how to:

- Create the Xcode project and add the iMessage Extension target
- Wire up the Shared source files to both targets
- Add the SwiftSoup dependency via Swift Package Manager
- Run and test in the Simulator and on a real device

## Dependencies

- [SwiftSoup](https://github.com/scinfu/SwiftSoup) — HTML parsing (add via Swift Package Manager)

## Attribution

All GIFs are sourced exclusively from [GifCities](https://gifcities.org), a project by the [Internet Archive](https://archive.org) preserving animated GIFs from the original Geocities websites. This app is an independent third-party client and is not affiliated with or endorsed by the Internet Archive.

Users are responsible for complying with applicable copyright law when sharing GIFs.
