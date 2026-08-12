import 'package:flutter/material.dart';

/// The only place a color index becomes a real [Color].
///
/// The four gameplay colors are the *only* saturated colors in the app; all UI
/// chrome is monochrome so that saturation always means "this is gameplay".
abstract final class Palette {
  /// Indexed by the logic layer's color index. Order is fixed — persisted skins
  /// and saved state refer to these by index.
  static const List<Color> game = [
    Color(0xFFFF3C7E), // 0 rose
    Color(0xFF00E5FF), // 1 cyan
    Color(0xFFFFC542), // 2 amber
    Color(0xFFA855F7), // 3 violet
  ];

  static Color of(int colorIndex) => game[colorIndex];

  // Background gradient endpoints; the world lerps between them by altitude.
  static const Color bgBottom = Color(0xFF0B0B12);
  static const Color bgTop = Color(0xFF151428);

  // Chrome.
  static const Color text = Color(0xFFF5F5FA);
  static const Color textMuted = Color(0xFF8B8BA3);
  static const Color surface = Color(0xFF1B1B26);
  static const Color overlayScrim = Color(0xCC07070C);
}
