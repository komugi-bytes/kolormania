import 'package:flutter/material.dart';

import 'palette.dart';
import 'typography.dart';

/// The Material theme the overlays are rendered under.
///
/// There is no light mode: the game is a dark neon canvas and a light chrome
/// would fight the gameplay colors, which are the only saturated things allowed
/// on screen. `MaterialApp.themeMode` should stay pinned to dark.
abstract final class AppTheme {
  static final ThemeData dark = _build();

  static ThemeData _build() {
    const scheme = ColorScheme.dark(
      // Chrome is monochrome, so "primary" is the near-white used for filled
      // affordances, not a brand hue.
      primary: Palette.text,
      onPrimary: Palette.bgBottom,
      secondary: Palette.textMuted,
      onSecondary: Palette.bgBottom,
      surface: Palette.surface,
      onSurface: Palette.text,
      error: Color(0xFFFF3C7E),
      onError: Palette.bgBottom,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: Palette.bgBottom,
      canvasColor: Palette.bgBottom,
      // Overlays sit above a live game; a ripple spreading over the panel edge
      // reads as a rendering bug, and every tappable in the kit has its own
      // press-scale feedback instead.
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      textTheme: _textTheme,
      iconTheme: const IconThemeData(color: Palette.text, size: 24),
      dividerTheme: DividerThemeData(
        color: Palette.textMuted.withValues(alpha: 0.18),
        thickness: 1,
        space: 1,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? Palette.bgBottom
                  : Palette.textMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? Palette.text
                  : Palette.surface,
        ),
        trackOutlineColor: WidgetStateProperty.all(
          Palette.textMuted.withValues(alpha: 0.4),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: Palette.textMuted,
          textStyle: AppType.body,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: const StadiumBorder(),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: Palette.text,
        linearTrackColor: Palette.surface,
      ),
      tooltipTheme: TooltipThemeData(
        textStyle: AppType.label.bright,
        decoration: BoxDecoration(
          color: Palette.surface,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  /// Only the slots the overlays actually use are mapped; anything else falls
  /// back to the Material defaults recolored by [ColorScheme].
  static final TextTheme _textTheme = TextTheme(
    displayLarge: AppType.display,
    displayMedium: AppType.display.copyWith(fontSize: 40, letterSpacing: -1),
    headlineSmall: AppType.title,
    titleLarge: AppType.title,
    titleMedium: AppType.title.copyWith(fontSize: 18),
    bodyLarge: AppType.body,
    bodyMedium: AppType.body,
    bodySmall: AppType.body.muted,
    labelLarge: AppType.title.copyWith(fontSize: 16),
    labelMedium: AppType.label,
    labelSmall: AppType.label,
  );
}
