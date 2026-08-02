import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallpapers_kit/wallpapers_kit.dart';

void main() {
  group('Wallpaper', () {
    test('defaults id to url when not provided', () {
      const wallpaper = Wallpaper(url: 'https://example.com/a.jpg');
      expect(wallpaper.id, 'https://example.com/a.jpg');
    });

    test('gridUrl falls back to url when no thumbnailUrl is set', () {
      const wallpaper = Wallpaper(url: 'https://example.com/a.jpg');
      expect(wallpaper.gridUrl, 'https://example.com/a.jpg');
    });

    test('gridUrl prefers thumbnailUrl when set', () {
      const wallpaper = Wallpaper(
        url: 'https://example.com/a.jpg',
        thumbnailUrl: 'https://example.com/a_thumb.jpg',
      );
      expect(wallpaper.gridUrl, 'https://example.com/a_thumb.jpg');
    });

    test('equality and hashCode are based on id', () {
      const a = Wallpaper(id: 'x', url: 'https://example.com/1.jpg');
      const b = Wallpaper(id: 'x', url: 'https://example.com/2.jpg');
      const c = Wallpaper(id: 'y', url: 'https://example.com/1.jpg');

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });
  });

  group('SharedPreferencesFavoritesStore', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('a wallpaper is not favorite until toggled', () async {
      final store = SharedPreferencesFavoritesStore();
      expect(await store.isFavorite('a'), isFalse);
    });

    test('toggling adds then removes from favorites', () async {
      final store = SharedPreferencesFavoritesStore();

      final addedNowFavorite = await store.toggleFavorite('a');
      expect(addedNowFavorite, isTrue);
      expect(await store.isFavorite('a'), isTrue);
      expect(await store.getFavoriteIds(), ['a']);

      final removedNowFavorite = await store.toggleFavorite('a');
      expect(removedNowFavorite, isFalse);
      expect(await store.isFavorite('a'), isFalse);
      expect(await store.getFavoriteIds(), isEmpty);
    });

    test('different instances sharing a key see the same persisted favorites',
        () async {
      final first = SharedPreferencesFavoritesStore();
      await first.toggleFavorite('a');

      final second = SharedPreferencesFavoritesStore();
      expect(await second.isFavorite('a'), isTrue);
    });

    test('a distinct preferencesKey isolates favorites', () async {
      final store = SharedPreferencesFavoritesStore();
      await store.toggleFavorite('a');

      final other =
          SharedPreferencesFavoritesStore(preferencesKey: 'other_key');
      expect(await other.isFavorite('a'), isFalse);
    });
  });
}
