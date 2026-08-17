import 'package:flutter_multimedia_gallery/src/models.dart';

/// Returns true when [item] is a video.
bool isVideo(GalleryItem item) => item.type == MediaType.video;
