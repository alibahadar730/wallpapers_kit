import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:gal/gal.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wallpaper_manager_plus/wallpaper_manager_plus.dart';

/// Where a wallpaper should be applied. Values match
/// [WallpaperManagerPlus]'s location constants.
enum WallpaperLocation {
  home(WallpaperManagerPlus.homeScreen, 'Home Screen'),
  lock(WallpaperManagerPlus.lockScreen, 'Lock Screen'),
  both(WallpaperManagerPlus.bothScreens, 'Both Screens');

  final int value;
  final String label;
  const WallpaperLocation(this.value, this.label);
}

/// The outcome of a [WallpaperActions] call, so callers can show their own
/// UI (snackbar, dialog, toast...) instead of the package deciding for them.
sealed class WallpaperActionResult {
  const WallpaperActionResult();
}

class WallpaperActionSuccess extends WallpaperActionResult {
  const WallpaperActionSuccess();
}

class WallpaperActionFailure extends WallpaperActionResult {
  final String message;
  const WallpaperActionFailure(this.message);
}

/// Permission was denied, so the action never ran.
class WallpaperActionPermissionDenied extends WallpaperActionResult {
  final String message;
  const WallpaperActionPermissionDenied(this.message);
}

/// Sets and downloads wallpapers.
///
/// Deliberately UI-free and ad-free: this class only performs the file I/O
/// and platform calls, and reports back a [WallpaperActionResult]. Gate it
/// behind your own confirmation dialog or rewarded ad in the host app —
/// [WallpaperViewer] exposes `onBeforeSetWallpaper`/`onBeforeDownload` hooks
/// for exactly that.
class WallpaperActions {
  const WallpaperActions._();

  /// Downloads [url] (via the shared [DefaultCacheManager] disk cache, so
  /// it's usually already local from having been displayed) and applies it
  /// as the wallpaper at [location].
  static Future<WallpaperActionResult> setWallpaper(
    String url,
    WallpaperLocation location,
  ) async {
    try {
      final file = await DefaultCacheManager().getSingleFile(url);
      await WallpaperManagerPlus().setWallpaper(file, location.value);
      return const WallpaperActionSuccess();
    } catch (e) {
      return WallpaperActionFailure('Failed to set wallpaper: $e');
    }
  }

  /// Downloads [url] and saves it to the device gallery under [album].
  static Future<WallpaperActionResult> downloadWallpaper(
    String url, {
    String album = 'Wallpapers',
  }) async {
    final permission = await _ensureGalleryPermission();
    if (permission != null) return permission;

    try {
      final file = await DefaultCacheManager().getSingleFile(url);
      final bytes = await file.readAsBytes();
      await Gal.putImageBytes(bytes, album: album);
      return const WallpaperActionSuccess();
    } catch (e) {
      return WallpaperActionFailure('Failed to save wallpaper: $e');
    }
  }

  /// Saving a newly-downloaded wallpaper to the gallery only ever *writes* a
  /// new file — it never reads or browses the user's existing photos — so on
  /// Android this needs no runtime permission at all from API 29 (scoped
  /// storage) onward. Only pre-scoped-storage Android (<29) still needs the
  /// legacy storage permission. Requesting a broad *read* permission here
  /// would be exactly the unnecessary broad media access Play's photo-picker
  /// policy rejects.
  static Future<WallpaperActionPermissionDenied?>
      _ensureGalleryPermission() async {
    if (kIsWeb) return null;

    if (Platform.isAndroid) {
      final sdkInt = (await DeviceInfoPlugin().androidInfo).version.sdkInt;
      if (sdkInt >= 29) return null;

      final status = await Permission.storage.request();
      if (status.isGranted || status.isLimited) return null;
    } else if (Platform.isIOS) {
      final status = await Permission.photosAddOnly.request();
      if (status.isGranted || status.isLimited) return null;
    } else {
      return null;
    }

    return const WallpaperActionPermissionDenied(
      'Storage permission is required to save wallpapers. Enable it in Settings.',
    );
  }
}
