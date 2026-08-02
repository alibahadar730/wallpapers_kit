import 'package:shared_preferences/shared_preferences.dart';

/// Persists favorited wallpaper ids.
///
/// The default [SharedPreferencesFavoritesStore] covers most apps. Implement
/// this interface yourself if you'd rather keep favorites in your own
/// database or sync them to a backend, then pass it to
/// [WallpaperGridView]/[WallpaperViewer] via `favoritesStore:`.
abstract class WallpaperFavoritesStore {
  Future<List<String>> getFavoriteIds();
  Future<bool> isFavorite(String id);

  /// Toggles [id] and returns the new favorite state.
  Future<bool> toggleFavorite(String id);
}

/// Default [WallpaperFavoritesStore] backed by [SharedPreferences].
class SharedPreferencesFavoritesStore implements WallpaperFavoritesStore {
  SharedPreferencesFavoritesStore(
      {String preferencesKey = 'wallpapers_kit_favorites'})
      : _key = preferencesKey;

  final String _key;

  List<String>? _cache;

  Future<List<String>> _load() async {
    final cached = _cache;
    if (cached != null) return cached;
    final prefs = await SharedPreferences.getInstance();
    return _cache = prefs.getStringList(_key) ?? <String>[];
  }

  @override
  Future<List<String>> getFavoriteIds() async =>
      List.unmodifiable(await _load());

  @override
  Future<bool> isFavorite(String id) async => (await _load()).contains(id);

  @override
  Future<bool> toggleFavorite(String id) async {
    final favorites = await _load();
    final isNowFavorite = !favorites.contains(id);
    if (isNowFavorite) {
      favorites.add(id);
    } else {
      favorites.remove(id);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, favorites);
    return isNowFavorite;
  }
}
