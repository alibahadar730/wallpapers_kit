import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../favorites/wallpaper_favorites_store.dart';
import '../models/wallpaper.dart';
import '../theme/wallpapers_kit_style.dart';
import 'wallpaper_viewer.dart';

const int _defaultPageSize = 20;

/// A themed, lazily-paginated grid of wallpapers.
///
/// Colors come from the surrounding [Theme] by default (see
/// [WallpapersKitStyle]), so the grid automatically matches your app's
/// current light/dark mode. Tapping a tile opens [WallpaperViewer]
/// positioned at that wallpaper, unless you supply [onWallpaperTap].
class WallpaperGridView extends StatefulWidget {
  final List<Wallpaper> wallpapers;

  /// Optional widget shown above the grid (e.g. a title, a category strip).
  /// Scrolls together with the grid inside the same [CustomScrollView].
  final Widget? header;

  /// Overrides the default "open [WallpaperViewer]" tap behavior.
  final void Function(BuildContext context, Wallpaper wallpaper)?
      onWallpaperTap;

  /// Called after returning from the viewer (e.g. to refresh a favorites
  /// list after the user un-favorited the wallpaper being viewed).
  final VoidCallback? onReturnFromViewer;

  final WallpaperFavoritesStore? favoritesStore;
  final WallpapersKitStyle style;

  /// How many tiles to render initially / add per scroll-triggered page.
  /// Only matters for long lists — grids shorter than this render fully.
  final int pageSize;

  /// Forwarded to [WallpaperViewer] — see its docs.
  final Future<bool> Function()? onBeforeSetWallpaper;
  final Future<bool> Function()? onBeforeDownload;

  final Widget Function(BuildContext context)? emptyBuilder;

  const WallpaperGridView({
    super.key,
    required this.wallpapers,
    this.header,
    this.onWallpaperTap,
    this.onReturnFromViewer,
    this.favoritesStore,
    this.style = const WallpapersKitStyle(),
    this.pageSize = _defaultPageSize,
    this.onBeforeSetWallpaper,
    this.onBeforeDownload,
    this.emptyBuilder,
  });

  @override
  State<WallpaperGridView> createState() => _WallpaperGridViewState();
}

class _WallpaperGridViewState extends State<WallpaperGridView> {
  final ScrollController _scrollController = ScrollController();
  late int _visibleCount = widget.pageSize;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant WallpaperGridView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.wallpapers != widget.wallpapers) {
      _visibleCount = widget.pageSize;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_visibleCount >= widget.wallpapers.length) return;
    final pixels = _scrollController.position.pixels;
    if (pixels >= _scrollController.position.maxScrollExtent - 200) {
      setState(() {
        _visibleCount = (_visibleCount + widget.pageSize)
            .clamp(0, widget.wallpapers.length);
      });
    }
  }

  void _openViewer(Wallpaper tapped) {
    if (widget.onWallpaperTap != null) {
      widget.onWallpaperTap!(context, tapped);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WallpaperViewer(
          wallpapers: widget.wallpapers,
          initialIndex: widget.wallpapers.indexOf(tapped),
          favoritesStore: widget.favoritesStore,
          style: widget.style,
          onBeforeSetWallpaper: widget.onBeforeSetWallpaper,
          onBeforeDownload: widget.onBeforeDownload,
        ),
      ),
    ).then((_) => widget.onReturnFromViewer?.call());
  }

  @override
  Widget build(BuildContext context) {
    final resolved = widget.style.resolve(context);
    final visible = widget.wallpapers.take(_visibleCount).toList();

    return ColoredBox(
      color: resolved.gridBackgroundColor,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          if (widget.header != null) SliverToBoxAdapter(child: widget.header),
          if (visible.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: widget.emptyBuilder?.call(context) ??
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No wallpapers found.',
                          textAlign: TextAlign.center),
                    ),
                  ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: resolved.gridCrossAxisCount,
                  mainAxisSpacing: resolved.gridSpacing,
                  crossAxisSpacing: resolved.gridSpacing,
                  childAspectRatio: resolved.gridChildAspectRatio,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _WallpaperTile(
                    wallpaper: visible[index],
                    resolved: resolved,
                    onTap: () => _openViewer(visible[index]),
                  ),
                  childCount: visible.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WallpaperTile extends StatelessWidget {
  final Wallpaper wallpaper;
  final ResolvedWallpapersKitStyle resolved;
  final VoidCallback onTap;

  const _WallpaperTile({
    required this.wallpaper,
    required this.resolved,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: resolved.tileBorderRadius,
        child: CachedNetworkImage(
          imageUrl: wallpaper.gridUrl,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.high,
          placeholder: (context, url) => Container(
            color: resolved.placeholderColor,
            child: const Center(child: Icon(Icons.wallpaper)),
          ),
          errorWidget: (context, url, error) => Container(
            color: resolved.placeholderColor,
            child: const Center(child: Icon(Icons.broken_image_outlined)),
          ),
        ),
      ),
    );
  }
}
