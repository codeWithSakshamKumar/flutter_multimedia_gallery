import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_multimedia_gallery/src/models.dart';
import 'package:flutter_multimedia_gallery/src/theme.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:video_player/video_player.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

/// Embeddable media carousel.
class MultimediaGalleryCarousel extends StatefulWidget {
  const MultimediaGalleryCarousel({
    super.key,
    required this.items,
    this.initialIndex = 0,
    this.height = 220,
    this.showThumbnails = true,
    this.openFullScreenOnTap = true,
    this.theme = const GalleryThemeData(),
    this.onItemChanged,
    this.onItemTap,
  });

  final List<GalleryItem> items;
  final int initialIndex;
  final double height;
  final bool showThumbnails;
  final bool openFullScreenOnTap;
  final GalleryThemeData theme;
  final ValueChanged<int>? onItemChanged;
  final ValueChanged<int>? onItemTap;

  @override
  State<MultimediaGalleryCarousel> createState() =>
      _MultimediaGalleryCarouselState();
}

class _MultimediaGalleryCarouselState extends State<MultimediaGalleryCarousel> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.items.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, widget.items.length - 1);
    _controller = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapCurrentItem() {
    widget.onItemTap?.call(_index);
    if (!widget.openFullScreenOnTap || widget.items.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultimediaGalleryPage(
          items: widget.items,
          initialIndex: _index,
          theme: widget.theme,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return _GalleryEmptyState(height: widget.height);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(widget.theme.borderRadius),
          child: GestureDetector(
            onTap: _onTapCurrentItem,
            child: SizedBox(
              height: widget.height,
              child: PageView.builder(
                controller: _controller,
                itemCount: widget.items.length,
                onPageChanged: (value) {
                  setState(() => _index = value);
                  widget.onItemChanged?.call(value);
                },
                itemBuilder: (context, index) => _GallerySlide(
                  item: widget.items[index],
                  fit: BoxFit.cover,
                  theme: widget.theme,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        AnimatedSmoothIndicator(
          activeIndex: _index,
          count: widget.items.length,
          effect: ExpandingDotsEffect(
            dotHeight: 7,
            dotWidth: 7,
            expansionFactor: 2.7,
            activeDotColor: widget.theme.activeDotColor,
            dotColor: widget.theme.inactiveDotColor,
          ),
        ),
        if (widget.showThumbnails && widget.items.length > 1) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 52,
            child: ListView.separated(
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              itemCount: widget.items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final bool selected = index == _index;
                return GestureDetector(
                  onTap: () {
                    _controller.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                    );
                  },
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected
                            ? widget.theme.activeDotColor
                            : Colors.transparent,
                        width: 1.6,
                      ),
                    ),
                    child: SizedBox(
                      width: 68,
                      height: 52,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: _GallerySlide(
                          item: widget.items[index],
                          fit: BoxFit.cover,
                          theme: widget.theme,
                          isThumbnail: true,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

/// Full-screen media gallery page.
class MultimediaGalleryPage extends StatefulWidget {
  const MultimediaGalleryPage({
    super.key,
    required this.items,
    this.initialIndex = 0,
    this.theme = const GalleryThemeData(),
  });

  final List<GalleryItem> items;
  final int initialIndex;
  final GalleryThemeData theme;

  @override
  State<MultimediaGalleryPage> createState() => _MultimediaGalleryPageState();
}

class _MultimediaGalleryPageState extends State<MultimediaGalleryPage> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.items.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, widget.items.length - 1);
    _controller = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.items.isEmpty
              ? 'Media'
              : widget.items[_index].title ?? 'Media ${_index + 1}',
        ),
      ),
      body: widget.items.isEmpty
          ? const Center(
              child: Text(
                'No media available',
                style: TextStyle(color: Colors.white70),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: widget.items.length,
                    onPageChanged: (value) => setState(() => _index = value),
                    itemBuilder: (context, index) => _GallerySlide(
                      item: widget.items[index],
                      fit: BoxFit.contain,
                      theme: widget.theme,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedSmoothIndicator(
                  activeIndex: _index,
                  count: widget.items.length,
                  effect: WormEffect(
                    dotHeight: 8,
                    dotWidth: 8,
                    activeDotColor: widget.theme.activeDotColor,
                    dotColor: widget.theme.inactiveDotColor,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
    );
  }
}

class _GallerySlide extends StatelessWidget {
  const _GallerySlide({
    required this.item,
    required this.fit,
    required this.theme,
    this.isThumbnail = false,
  });

  final GalleryItem item;
  final BoxFit fit;
  final GalleryThemeData theme;
  final bool isThumbnail;

  @override
  Widget build(BuildContext context) {
    if (item.type == MediaType.video) {
      return Stack(
        fit: StackFit.expand,
        children: [
          item.thumbnailUrl != null && item.thumbnailUrl!.isNotEmpty
              ? _NetworkMedia(url: item.thumbnailUrl!, fit: fit)
              : _VideoThumbnailView(videoUrl: item.url, fit: fit),
          if (!isThumbnail)
            Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: IconButton(
                  icon: Icon(Icons.play_arrow, color: theme.playIconColor),
                  iconSize: 42,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => _VideoPlayerPage(item: item),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      );
    }
    return _NetworkMedia(url: item.url, fit: fit);
  }
}

class _NetworkMedia extends StatelessWidget {
  const _NetworkMedia({required this.url, required this.fit});

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      placeholder: (context, _) => const ColoredBox(
        color: Color(0xFF1A1A1A),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      errorWidget: (context, _, __) => const ColoredBox(
        color: Color(0xFF1A1A1A),
        child: Center(
          child: Icon(Icons.broken_image_outlined, color: Colors.white54),
        ),
      ),
    );
  }
}

class _VideoThumbnailView extends StatelessWidget {
  const _VideoThumbnailView({required this.videoUrl, required this.fit});

  final String videoUrl;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: VideoThumbnail.thumbnailData(
        video: videoUrl,
        imageFormat: ImageFormat.JPEG,
        quality: 70,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.data != null) {
          return Image.memory(snapshot.data!, fit: fit);
        }
        return const ColoredBox(
          color: Color(0xFF1A1A1A),
          child: Center(child: Icon(Icons.videocam, color: Colors.white60)),
        );
      },
    );
  }
}

class _VideoPlayerPage extends StatefulWidget {
  const _VideoPlayerPage({required this.item});

  final GalleryItem item;

  @override
  State<_VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<_VideoPlayerPage> {
  VideoPlayerController? _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.item.url))
      ..initialize().then((_) {
        if (mounted) setState(() {});
      });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.item.title ?? 'Video'),
      ),
      body: controller == null || !controller.value.isInitialized
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    VideoPlayer(controller),
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                      ),
                      onPressed: () {
                        if (controller.value.isPlaying) {
                          controller.pause();
                        } else {
                          controller.play();
                        }
                        setState(() {});
                      },
                      icon: Icon(
                        controller.value.isPlaying
                            ? Icons.pause
                            : Icons.play_arrow,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _GalleryEmptyState extends StatelessWidget {
  const _GalleryEmptyState({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: const Text(
        'No media available',
        style: TextStyle(color: Colors.white70),
      ),
    );
  }
}
