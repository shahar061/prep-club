import 'package:flutter/widgets.dart';

/// The Prep Club palette, taken from the approved design canvas.
abstract final class AppColors {
  static const cream = Color(0xFFFFF7EE);
  static const ink = Color(0xFF1C1B2E);
  static const inkSoft = Color(0xFF5B5A6E);
  static const inkMuted = Color(0xFF6E6C80);
  static const white = Color(0xFFFFFFFF);
  static const line = Color(0xFFE9E4DA);
  static const dash = Color(0xFFC9C3B8);

  static const tomato = Color(0xFFFF6B3D);
  static const lime = Color(0xFFC8F560);
  static const sun = Color(0xFFFFD24A);
  static const grape = Color(0xFF8B7CFF);
  static const mint = Color(0xFF7FE3C4);
  static const pink = Color(0xFFFF9EC4);

  /// Colors cycled through for recipe thumbnails that have no image yet.
  static const recipeSwatches = [pink, mint, sun, tomato, grape, lime];
}

/// Shared shape constants: chunky 2px ink borders and hard offset shadows.
abstract final class AppShape {
  static const borderWidth = 2.0;
  static const radiusS = 12.0;
  static const radiusM = 16.0;
  static const radiusL = 22.0;
  static const pill = 999.0;
}
