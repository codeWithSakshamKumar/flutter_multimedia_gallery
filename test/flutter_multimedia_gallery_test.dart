import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_multimedia_gallery/flutter_multimedia_gallery.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

void main() {
  testWidgets('carousel renders empty state for empty list', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MultimediaGalleryCarousel(items: []),
        ),
      ),
    );

    expect(find.text('No media available'), findsOneWidget);
  });

  testWidgets('carousel renders media indicator for list', (tester) async {
    const items = [
      GalleryItem(url: 'https://example.com/one.jpg', type: MediaType.image),
      GalleryItem(url: 'https://example.com/two.jpg', type: MediaType.image),
    ];

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MultimediaGalleryCarousel(
            items: items,
            openFullScreenOnTap: false,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(AnimatedSmoothIndicator), findsOneWidget);
  });
}
