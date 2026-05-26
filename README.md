# WallpaperChanger

SwiftUI iOS app scaffold that curates wallpapers from a remote service using the user's preferred topics, cadence, and download rules. Because iOS does not expose a public API for changing the system wallpaper automatically, the app downloads or generates an image, shows a full-size preview, and saves it to the Photos library (or shares it) so the user can apply it manually through the system wallpaper picker.

## Project layout

- `WallpaperChanger.xcodeproj` — Xcode project configured for iOS 16 and later.
- `WallpaperChanger/` — App sources, assets, and configuration files.
    - `Models/` — `WallpaperPreference` and `WallpaperTopic` data models plus persistence.
    - `ViewModels/` — `WallpaperViewModel` binds the UI to services, handles refresh cadence, and invokes saves.
    - `Services/` — Remote HTTP client, placeholder renderer, scheduler, and Photos integration.
    - `Views/` — SwiftUI components including the preference editor.
    - `Assets.xcassets` & `Preview Content/` — Placeholder assets for builds and previews.

## Remote image workflow

`RemoteImageService` expects a POST endpoint (defaults to `https://example.com/api/wallpapers`) that accepts a JSON payload `{ topics: [String], style: String, brightnessBoost: Double }` and responds either with raw image bytes or JSON `{ "imageUrl": "https://..." }`. Update the `RemoteImageService` initializer (see `WallpaperViewModel`) with your production endpoint, headers, and auth requirements. The service currently falls back to a generated gradient placeholder if decoding fails.

## Photos access and manual wallpaper changes

`WallpaperManager` saves the current image to the Photos library after requesting `PHPhotoLibrary` permission. Users still need to apply the saved wallpaper manually inside iOS Settings, due to platform restrictions on programmatic wallpaper changes.

## Getting started

1. Open `WallpaperChanger.xcodeproj` in Xcode 15+.
2. Set your development team under the project Signing settings.
3. Update the bundle identifier if needed, then build & run on an iOS 16+ simulator or device.
4. Configure your wallpaper topics and tap **Regenerate** to fetch from the remote service. Use **Save** to push the preview into Photos or **Share** to hand the image to the system share sheet.

Feel free to extend the networking layer with authentication, caching, or offline fallbacks, and wire up Background App Refresh or push notifications if you need unattended wallpaper schedules.
