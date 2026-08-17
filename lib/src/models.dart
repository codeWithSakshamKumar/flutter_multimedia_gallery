/// Type of media rendered by the gallery.
enum MediaType {
  image,
  video,
}

/// Single gallery item passed from host application.
class GalleryItem {
  const GalleryItem({
    required this.url,
    required this.type,
    this.thumbnailUrl,
    this.title,
    this.id,
  });

  /// Full media URL or absolute file path.
  final String url;

  /// Optional image used for video preview.
  final String? thumbnailUrl;

  /// Optional title shown in full-screen app bar.
  final String? title;

  /// Optional stable id for tracking taps or analytics.
  final String? id;

  /// Media type for this item.
  final MediaType type;
}
