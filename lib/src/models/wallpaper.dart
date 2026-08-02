/// A single wallpaper entry.
///
/// The package doesn't care where [url] points — a network URL and a local
/// file path both work, since every widget renders it through
/// [CachedNetworkImageProvider]-compatible loading. Bring your own list from
/// wherever you like: a hardcoded list, your backend, Firebase Remote
/// Config, etc. There is no bundled catalog and no built-in network client.
class Wallpaper {
  /// Stable identifier, used as a favorites key. Defaults to [url] if you
  /// don't have a separate id.
  final String id;

  /// Full-resolution image URL (or local file path).
  final String url;

  /// Optional smaller image used in grids; falls back to [url] when null.
  final String? thumbnailUrl;

  /// Optional category name, e.g. for grouping in a category strip.
  final String? category;

  const Wallpaper({
    required this.url,
    String? id,
    this.thumbnailUrl,
    this.category,
  }) : id = id ?? url;

  String get gridUrl => thumbnailUrl ?? url;

  @override
  bool operator ==(Object other) => other is Wallpaper && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Wallpaper(id: $id, category: $category)';
}
