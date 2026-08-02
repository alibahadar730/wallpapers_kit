import 'package:flutter/material.dart';

/// Visual knobs for wallpapers_kit widgets.
///
/// Every color here defaults to `null`, which means "derive it from
/// `Theme.of(context)`" — that's what makes the grid/viewer/favorites
/// screens automatically follow your app's light/dark [ThemeMode] with zero
/// configuration. Only set a field if you want to override the app theme
/// for these widgets specifically (e.g. the full-screen viewer staying
/// black-on-white regardless of theme, like a camera app would).
@immutable
class WallpapersKitStyle {
  final Color? gridBackgroundColor;
  final Color? placeholderColor;
  final Color? viewerBackgroundColor;
  final Color? viewerOverlayIconColor;
  final Color? favoriteActiveColor;
  final double gridSpacing;
  final double gridCrossAxisCount;
  final double gridChildAspectRatio;
  final BorderRadius tileBorderRadius;

  const WallpapersKitStyle({
    this.gridBackgroundColor,
    this.placeholderColor,
    this.viewerBackgroundColor,
    this.viewerOverlayIconColor,
    this.favoriteActiveColor,
    this.gridSpacing = 10,
    this.gridCrossAxisCount = 2,
    this.gridChildAspectRatio = 0.62,
    this.tileBorderRadius = const BorderRadius.all(Radius.circular(14)),
  });

  /// Resolves every `null` field against [context]'s current [ThemeData],
  /// so callers never have to null-check.
  ResolvedWallpapersKitStyle resolve(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ResolvedWallpapersKitStyle(
      gridBackgroundColor: gridBackgroundColor ?? theme.scaffoldBackgroundColor,
      placeholderColor: placeholderColor ?? scheme.surfaceContainerHighest,
      viewerBackgroundColor: viewerBackgroundColor ?? Colors.black,
      viewerOverlayIconColor: viewerOverlayIconColor ?? Colors.white,
      favoriteActiveColor: favoriteActiveColor ?? Colors.redAccent,
      gridSpacing: gridSpacing,
      gridCrossAxisCount: gridCrossAxisCount.round(),
      gridChildAspectRatio: gridChildAspectRatio,
      tileBorderRadius: tileBorderRadius,
    );
  }
}

/// [WallpapersKitStyle] with every field resolved to a concrete [Color] —
/// see [WallpapersKitStyle.resolve].
@immutable
class ResolvedWallpapersKitStyle {
  final Color gridBackgroundColor;
  final Color placeholderColor;
  final Color viewerBackgroundColor;
  final Color viewerOverlayIconColor;
  final Color favoriteActiveColor;
  final double gridSpacing;
  final int gridCrossAxisCount;
  final double gridChildAspectRatio;
  final BorderRadius tileBorderRadius;

  const ResolvedWallpapersKitStyle({
    required this.gridBackgroundColor,
    required this.placeholderColor,
    required this.viewerBackgroundColor,
    required this.viewerOverlayIconColor,
    required this.favoriteActiveColor,
    required this.gridSpacing,
    required this.gridCrossAxisCount,
    required this.gridChildAspectRatio,
    required this.tileBorderRadius,
  });
}
