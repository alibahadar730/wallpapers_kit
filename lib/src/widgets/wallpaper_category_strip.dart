import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/wallpapers_kit_style.dart';

/// A named group of wallpapers, used only to build a [WallpaperCategoryStrip]
/// tile — pass your own list of these, one per category.
@immutable
class WallpaperCategory {
  final String title;
  final String thumbnailUrl;

  const WallpaperCategory({required this.title, required this.thumbnailUrl});
}

/// Horizontally-scrolling row of category tiles, themed to match the app.
/// Typically placed in a [WallpaperGridView]'s `header:`.
class WallpaperCategoryStrip extends StatelessWidget {
  final List<WallpaperCategory> categories;
  final void Function(WallpaperCategory category) onCategoryTap;
  final WallpapersKitStyle style;
  final double height;
  final double tileWidth;

  const WallpaperCategoryStrip({
    super.key,
    required this.categories,
    required this.onCategoryTap,
    this.style = const WallpapersKitStyle(),
    this.height = 84,
    this.tileWidth = 130,
  });

  @override
  Widget build(BuildContext context) {
    final resolved = style.resolve(context);
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final category = categories[index];
          return GestureDetector(
            onTap: () => onCategoryTap(category),
            child: ClipRRect(
              borderRadius: resolved.tileBorderRadius,
              child: Stack(
                children: [
                  CachedNetworkImage(
                    imageUrl: category.thumbnailUrl,
                    width: tileWidth,
                    height: height,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                        width: tileWidth, color: resolved.placeholderColor),
                  ),
                  Container(
                      width: tileWidth, height: height, color: Colors.black38),
                  Positioned(
                    left: 8,
                    right: 8,
                    bottom: 8,
                    child: Text(
                      category.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
