import 'package:flutter/material.dart';

import '../favorites/wallpaper_favorites_store.dart';
import '../models/wallpaper.dart';
import '../theme/wallpapers_kit_style.dart';
import 'wallpaper_grid.dart';

/// Grid of the user's favorited wallpapers, backed by [favoritesStore].
///
/// [allWallpapers] is the full catalog you already have in memory (the same
/// list you pass to [WallpaperGridView] elsewhere) — this widget filters it
/// down to whatever ids [favoritesStore] currently has favorited. There's no
/// separate network fetch.
class WallpaperFavoritesView extends StatefulWidget {
  final List<Wallpaper> allWallpapers;
  final WallpaperFavoritesStore favoritesStore;
  final WallpapersKitStyle style;
  final Widget Function(BuildContext context)? emptyBuilder;
  final Future<bool> Function()? onBeforeSetWallpaper;
  final Future<bool> Function()? onBeforeDownload;
  final void Function(int index)? onPageChanged;
  final int? scrollMilestoneWallpaperCount;
  final VoidCallback? onScrollMilestone;

  const WallpaperFavoritesView({
    super.key,
    required this.allWallpapers,
    required this.favoritesStore,
    this.style = const WallpapersKitStyle(),
    this.emptyBuilder,
    this.onBeforeSetWallpaper,
    this.onBeforeDownload,
    this.onPageChanged,
    this.scrollMilestoneWallpaperCount,
    this.onScrollMilestone,
  });

  @override
  State<WallpaperFavoritesView> createState() => _WallpaperFavoritesViewState();
}

class _WallpaperFavoritesViewState extends State<WallpaperFavoritesView> {
  List<Wallpaper>? _favorites;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final ids = (await widget.favoritesStore.getFavoriteIds()).toSet();
    final favorites =
        widget.allWallpapers.where((w) => ids.contains(w.id)).toList();
    if (mounted) setState(() => _favorites = favorites);
  }

  @override
  Widget build(BuildContext context) {
    final favorites = _favorites;
    if (favorites == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return WallpaperGridView(
      wallpapers: favorites,
      favoritesStore: widget.favoritesStore,
      style: widget.style,
      onReturnFromViewer: _loadFavorites,
      onBeforeSetWallpaper: widget.onBeforeSetWallpaper,
      onBeforeDownload: widget.onBeforeDownload,
      onPageChanged: widget.onPageChanged,
      scrollMilestoneWallpaperCount: widget.scrollMilestoneWallpaperCount,
      onScrollMilestone: widget.onScrollMilestone,
      emptyBuilder: widget.emptyBuilder ??
          (context) => const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No favorite wallpapers yet.\nTap the heart icon on a wallpaper to save it here.',
                  textAlign: TextAlign.center,
                ),
              ),
    );
  }
}
