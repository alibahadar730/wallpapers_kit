## 0.1.0

* Initial release.
* `Wallpaper` model — bring your own list from anywhere (network, assets, backend).
* `WallpaperGridView`, `WallpaperCategoryStrip`, `WallpaperViewer`, `WallpaperFavoritesView` — all themed via `Theme.of(context)`, so they follow your app's light/dark `ThemeMode` automatically.
* `WallpaperActions` — set wallpaper (home/lock/both) and download to gallery.
* `WallpaperFavoritesStore` — pluggable favorites persistence, with a `SharedPreferences`-backed default.
* `onBeforeSetWallpaper` / `onBeforeDownload` hooks so host apps can gate actions behind their own ads, dialogs, or paywalls — the package itself ships no ad dependency.
