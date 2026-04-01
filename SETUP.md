# GifCities — Xcode Setup Guide

All Swift source files are ready. Follow these steps in Xcode to wire them together.

---

## 1. Create the base Xcode project

1. Open Xcode → **File → New → Project**
2. Choose **iOS → App**, click Next
3. Fill in:
   - **Product Name**: `GifCities`
   - **Interface**: SwiftUI
   - **Language**: Swift
   - **Bundle Identifier**: `com.yourname.gifcities` (replace with yours)
   - **Minimum Deployments**: iOS 16.0
4. Save the project **inside** this folder (`Gif cities app 2/`).
   Xcode will create `GifCities/GifCities.xcodeproj` and a `GifCities/` source group.

---

## 2. Replace the generated container-app files

Xcode generates placeholder `ContentView.swift` and `GifCitiesApp.swift` files.
Replace them with the ones from `GifCitiesApp/`:

1. In Xcode's Project Navigator, delete the generated `ContentView.swift` and
   `<AppName>App.swift` (move to Trash).
2. Drag the three files from `GifCitiesApp/` into the app's source group:
   - `GifCitiesApp.swift`
   - `ContentView.swift`
   - `AboutView.swift`
3. When prompted, choose **Copy items if needed** and ensure the target checkbox
   is set to the container app target.

---

## 3. Add the iMessage Extension target

1. **File → New → Target**
2. Under iOS, choose **iMessage Extension**, click Next
3. Fill in:
   - **Product Name**: `GifCitiesMessages`
   - **Bundle Identifier**: `com.yourname.gifcities.messages`
     *(must be prefixed by the container app's bundle ID)*
   - **Starting Point**: leave as default
4. Click Finish. Xcode creates `GifCitiesMessages/` with a generated
   `MessagesViewController.swift` and `Info.plist`.

### Replace the generated MessagesViewController
1. Delete Xcode's generated `MessagesViewController.swift` (move to Trash).
2. Drag in `GifCitiesMessages/MessagesViewController.swift` from this folder.
3. **Target membership**: ensure it is checked for `GifCitiesMessages` only.

### Update the extension Info.plist
Xcode generates its own `Info.plist` for the extension target. You only need to
**add** the `NSExtension` dictionary if it isn't already present. Check that the
plist contains:

```xml
<key>NSExtension</key>
<dict>
    <key>NSExtensionPointIdentifier</key>
    <string>com.apple.message-payload-provider</string>
    <key>NSExtensionPrincipalClass</key>
    <string>$(PRODUCT_MODULE_NAME).MessagesViewController</string>
    <key>NSExtensionAttributes</key>
    <dict>
        <key>IntentsSupported</key>
        <array/>
    </dict>
</dict>
```

Xcode's target template usually sets this correctly; just verify.

---

## 4. Create the Shared group

The `Shared/` files are used by **both** targets.

1. In the Project Navigator, right-click on the project root → **New Group** →
   name it `Shared`.
2. Inside `Shared`, create three sub-groups: `Models`, `Services`, `Views`.
3. Drag the files in:

| File | Group |
|------|-------|
| `Shared/Models/GifItem.swift` | Shared → Models |
| `Shared/Services/GifCitiesService.swift` | Shared → Services |
| `Shared/Views/GifGridView.swift` | Shared → Views |
| `Shared/Views/GifSearchView.swift` | Shared → Views |

4. For **each** of these files, open the **File Inspector** (right panel) and
   check **both** targets: `GifCities` and `GifCitiesMessages`.

---

## 5. Add SwiftSoup via Swift Package Manager

SwiftSoup is used by `GifCitiesService` for HTML parsing.

1. **File → Add Package Dependencies…**
2. Enter the URL: `https://github.com/scinfu/SwiftSoup`
3. Accept the default version (latest release), click **Add Package**.
4. In the **Add to Target** sheet, check **both** `GifCities` and
   `GifCitiesMessages`. Click **Add Package**.

---

## 6. Build settings to verify

| Setting | Value |
|---------|-------|
| Swift Language Version | Swift 5 (default) |
| Minimum Deployments | iOS 16.0 |
| Extension bundle ID prefix | must start with container bundle ID |

---

## 7. Run and test in the Simulator

1. In the Scheme selector, choose **GifCitiesMessages**.
2. Press **Run (⌘R)**.
3. Xcode asks which app to launch: choose **Messages**.
4. In the Simulator's Messages app:
   - Open an existing conversation (or start a new one).
   - Tap the **⊕ (apps)** button in the message compose area.
   - Scroll the app drawer to find **GifCities** and tap it.
5. The extension opens. Verify:
   - Default "vintage" GIF search loads automatically.
   - Entering a query and tapping Search returns results.
   - "Load More" fetches the next page.
   - Tapping a GIF inserts the animated file into the conversation.
   - The "GIFs from GifCities (Internet Archive)" footer is always visible.

> **Note**: Actual GIF *sending* only works on a **real device** because the
> Simulator cannot send messages. On the Simulator, `insertAttachment` will
> visually populate the compose field but cannot complete the send.

---

## 8. Test on a real device

1. Plug in your iPhone and select it as the run destination.
2. Ensure you have a valid **Development Team** set on both targets (Xcode →
   project → Signing & Capabilities).
3. Run the `GifCitiesMessages` scheme.
4. Open Messages, start a conversation with another number, and tap the extension.

---

## Assumptions & things to double-check

- **GifCities search URL**: `https://gifcities.org/search?q=QUERY&offset=0&page_size=200`
  Verify this still works; the site may change layout.
- **blob.gifcities.org**: GIF URLs use this CDN hostname. No App Transport
  Security exceptions are needed (it's HTTPS).
- **Default search term**: The app opens with `q=vintage`. Change the string
  `"vintage"` in `GifSearchView.swift` (`committedQuery` initial value) if you
  prefer a different default.
- **Page size**: Confirmed as 200 from the GifCities HTML form hidden input.
