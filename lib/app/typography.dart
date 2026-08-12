import 'package:flutter/widgets.dart';

import 'palette.dart';

/// The whole type system, in four sizes.
///
/// A casual game reads at arm's length on a phone: anything below ~13sp or a
/// fifth size on screen turns into noise. Every overlay composes from these
/// four styles, so a change here restyles the entire app.
///
/// The font is the platform default that ships with the engine — no font asset
/// and no runtime fetch, so a cold start never blocks on glyphs.
abstract final class AppType {
  /// Score, tallies and the title. Tabular figures so a counting-up number
  /// does not jitter as digit widths change.
  static const TextStyle display = TextStyle(
    fontSize: 56,
    height: 1.05,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.5,
    color: Palette.text,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Panel headings and button labels.
  static const TextStyle title = TextStyle(
    fontSize: 22,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
    color: Palette.text,
  );

  /// Running text: settings rows, skin names, explanations.
  static const TextStyle body = TextStyle(
    fontSize: 16,
    height: 1.35,
    fontWeight: FontWeight.w500,
    color: Palette.text,
  );

  /// Small all-caps captions: prices, "BEST", "NEW BEST", credits.
  static const TextStyle label = TextStyle(
    fontSize: 12,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.4,
    color: Palette.textMuted,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}

/// Chrome text may only ever be [Palette.text] or [Palette.textMuted]; these
/// two helpers exist so no overlay is tempted to reach for another grey.
extension AppTypeShades on TextStyle {
  TextStyle get muted => copyWith(color: Palette.textMuted);

  TextStyle get bright => copyWith(color: Palette.text);
}
