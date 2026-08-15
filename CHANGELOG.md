## 0.2.0

* Raised `permission_handler` to `^13.0.0` and `device_info_plus` to `^13.2.0` (was `^12.0.3`/`^12.4.0`) — the previous constraints excluded the current stable release of both, which pub.dev's dependency-freshness check flags. `permission_handler` 13.0.0 requires Android `compileSdk 37`; the example app now sets `compileSdk = maxOf(flutter.compileSdkVersion, 37)` to guarantee that floor.
* Shortened the `pubspec.yaml` description to fit pub.dev's 180-character limit (was 221 characters, scoring 0/10 on "Provide a valid pubspec.yaml").
* Trimmed the README to the essential install/usage steps.

## 0.1.0

* Initial release.
* `Wallpaper` model — bring your own list from anywhere (network, assets, backend).
* `WallpaperGridView`, `WallpaperCategoryStrip`, `WallpaperViewer`, `WallpaperFavoritesView` — all themed via `Theme.of(context)`, so they follow your app's light/dark `ThemeMode` automatically.
* `WallpaperActions` — set wallpaper (home/lock/both) and download to gallery.
* `WallpaperFavoritesStore` — pluggable favorites persistence, with a `SharedPreferences`-backed default.
* `onBeforeSetWallpaper` / `onBeforeDownload` hooks so host apps can gate actions behind their own ads, dialogs, or paywalls — the package itself ships no ad dependency.
