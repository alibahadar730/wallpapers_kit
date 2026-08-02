import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../actions/wallpaper_actions.dart';
import '../favorites/wallpaper_favorites_store.dart';
import '../models/wallpaper.dart';
import '../theme/wallpapers_kit_style.dart';

/// Full-screen, swipeable wallpaper viewer with favorite/info/download/
/// set-as-wallpaper actions.
///
/// This widget performs no ad gating and shows no ads. If you want to gate
/// downloads or setting a wallpaper behind a rewarded ad (or anything else —
/// a confirmation dialog, a paywall check), pass [onBeforeDownload] /
/// [onBeforeSetWallpaper]: return `true` to let the action proceed, `false`
/// to cancel it. Left `null`, actions run immediately.
class WallpaperViewer extends StatefulWidget {
  final List<Wallpaper> wallpapers;
  final int initialIndex;
  final WallpaperFavoritesStore? favoritesStore;
  final WallpapersKitStyle style;
  final Future<bool> Function()? onBeforeSetWallpaper;
  final Future<bool> Function()? onBeforeDownload;
  final void Function(int index)? onPageChanged;

  const WallpaperViewer({
    super.key,
    required this.wallpapers,
    this.initialIndex = 0,
    this.favoritesStore,
    this.style = const WallpapersKitStyle(),
    this.onBeforeSetWallpaper,
    this.onBeforeDownload,
    this.onPageChanged,
  });

  @override
  State<WallpaperViewer> createState() => _WallpaperViewerState();
}

class _WallpaperViewerState extends State<WallpaperViewer> {
  late final PageController _pageController =
      PageController(initialPage: widget.initialIndex);
  late int _currentIndex = widget.initialIndex;
  bool _isFavorite = false;
  bool _isBusy = false;
  bool _isProcessing = false;

  WallpaperFavoritesStore? get _favoritesStore => widget.favoritesStore;

  Wallpaper get _currentWallpaper => widget.wallpapers[_currentIndex];

  @override
  void initState() {
    super.initState();
    _loadFavoriteState();
  }

  Future<void> _loadFavoriteState() async {
    final store = _favoritesStore;
    if (store == null) return;
    final isFav = await store.isFavorite(_currentWallpaper.id);
    if (mounted) setState(() => _isFavorite = isFav);
  }

  void _onPageChanged(int index) {
    HapticFeedback.mediumImpact();
    setState(() => _currentIndex = index);
    _loadFavoriteState();
    widget.onPageChanged?.call(index);
  }

  Future<void> _toggleFavorite() async {
    final store = _favoritesStore;
    if (store == null) return;
    HapticFeedback.lightImpact();
    final isNowFavorite = await store.toggleFavorite(_currentWallpaper.id);
    if (mounted) setState(() => _isFavorite = isNowFavorite);
  }

  Future<void> _showInfo() async {
    final image = CachedNetworkImageProvider(_currentWallpaper.url);
    final stream = image.resolve(const ImageConfiguration());
    final completer = Completer<ImageInfo>();
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        if (!completer.isCompleted) completer.complete(info);
        stream.removeListener(listener);
      },
      onError: (error, stackTrace) {
        if (!completer.isCompleted) completer.completeError(error);
        stream.removeListener(listener);
      },
    );
    stream.addListener(listener);

    try {
      final info = await completer.future;
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Wallpaper Info'),
          content: Text('${info.image.width} x ${info.image.height} px'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK')),
          ],
        ),
      );
    } catch (_) {
      if (mounted) _showMessage('Failed to load image info');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _download() async {
    if (_isProcessing) return;
    _isProcessing = true;
    setState(() => _isBusy = true);

    final canProceed = await widget.onBeforeDownload?.call() ?? true;
    if (!canProceed || !mounted) {
      if (mounted) setState(() => _isBusy = false);
      _isProcessing = false;
      return;
    }

    final result =
        await WallpaperActions.downloadWallpaper(_currentWallpaper.url);
    if (mounted) {
      setState(() => _isBusy = false);
      switch (result) {
        case WallpaperActionSuccess():
          _showMessage('Wallpaper saved to gallery');
        case WallpaperActionFailure(:final message):
        case WallpaperActionPermissionDenied(:final message):
          _showMessage(message);
      }
    }
    _isProcessing = false;
  }

  Future<void> _pickSetWallpaperLocation() async {
    if (_isProcessing) return;
    _isProcessing = true;
    setState(() => _isBusy = true);

    final location = await showModalBottomSheet<WallpaperLocation>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Set Wallpaper For',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            for (final location in WallpaperLocation.values)
              ListTile(
                leading: const Icon(Icons.check_circle_outline),
                title: Text(location.label),
                onTap: () => Navigator.pop(context, location),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (location == null || !mounted) {
      if (mounted) setState(() => _isBusy = false);
      _isProcessing = false;
      return;
    }

    final canProceed = await widget.onBeforeSetWallpaper?.call() ?? true;
    if (!canProceed || !mounted) {
      if (mounted) setState(() => _isBusy = false);
      _isProcessing = false;
      return;
    }

    final result =
        await WallpaperActions.setWallpaper(_currentWallpaper.url, location);
    if (mounted) {
      setState(() => _isBusy = false);
      switch (result) {
        case WallpaperActionSuccess():
          _showMessage('Wallpaper set to ${location.label}');
        case WallpaperActionFailure(:final message):
        case WallpaperActionPermissionDenied(:final message):
          _showMessage(message);
      }
    }
    _isProcessing = false;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resolved = widget.style.resolve(context);
    return Scaffold(
      backgroundColor: resolved.viewerBackgroundColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.wallpapers.length,
            onPageChanged: _onPageChanged,
            itemBuilder: (context, index) => CachedNetworkImage(
              imageUrl: widget.wallpapers[index].url,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
                  const Center(child: CircularProgressIndicator()),
              errorWidget: (context, url, error) => Icon(
                Icons.broken_image_outlined,
                color: resolved.viewerOverlayIconColor.withValues(alpha: 0.4),
                size: 64,
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.close,
                        color: resolved.viewerOverlayIconColor),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.info_outline,
                            color: resolved.viewerOverlayIconColor),
                        onPressed: _showInfo,
                      ),
                      if (_favoritesStore != null)
                        IconButton(
                          icon: Icon(
                            _isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: _isFavorite
                                ? resolved.favoriteActiveColor
                                : resolved.viewerOverlayIconColor,
                          ),
                          onPressed: _toggleFavorite,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ActionButton(
                      icon: Icons.download_rounded,
                      label: 'Download',
                      onTap: _isBusy ? null : _download,
                      resolved: resolved,
                    ),
                    _ActionButton(
                      icon: Icons.wallpaper,
                      label: 'Set Wallpaper',
                      onTap: _isBusy ? null : _pickSetWallpaperLocation,
                      resolved: resolved,
                      isPrimary: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_isBusy)
            ColoredBox(
              color: resolved.viewerBackgroundColor,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(
                      'Please wait…',
                      style: TextStyle(
                        color: resolved.viewerOverlayIconColor
                            .withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final ResolvedWallpapersKitStyle resolved;
  final bool isPrimary;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.resolved,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: isPrimary
                  ? theme.colorScheme.primary
                  : resolved.viewerOverlayIconColor.withValues(alpha: 0.24),
              child: Icon(
                icon,
                color: isPrimary
                    ? theme.colorScheme.onPrimary
                    : resolved.viewerOverlayIconColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(label,
                style: TextStyle(
                    color: resolved.viewerOverlayIconColor, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
