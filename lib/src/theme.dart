import 'package:flutter/material.dart';

/// Visual configuration for gallery widgets.
class GalleryThemeData {
  const GalleryThemeData({
    this.borderRadius = 16,
    this.backgroundColor = const Color(0xFF101114),
    this.activeDotColor = Colors.white,
    this.inactiveDotColor = const Color(0x80FFFFFF),
    this.playIconColor = Colors.white,
  });

  final double borderRadius;
  final Color backgroundColor;
  final Color activeDotColor;
  final Color inactiveDotColor;
  final Color playIconColor;
}
