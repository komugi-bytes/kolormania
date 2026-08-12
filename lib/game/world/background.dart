import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flame/components.dart';

import '../../app/palette.dart';
import '../../app/game_variant.dart';
import '../../logic/constants.dart';
import '../color_switch_game.dart';

/// Altitude-reactive gradient plus a two-layer parallax dust field.
///
/// Mounted as the camera's *backdrop*, so it renders in fixed viewport
/// coordinates (0,0)–(gameWidth,gameHeight) and never has to be moved to track
/// the camera. It also keeps rendering while the simulation is stopped, which
/// is what makes the menu and pause screens look alive without running the sim.
///
/// This covers every pixel every frame, so the two expensive things — building
/// the gradient shader and allocating point buffers — are done only when the
/// altitude actually crosses into a new band.
class Background extends Component with HasGameReference<ColorSwitchGame> {
  Background({required this.variant, this.seed = 20240719});

  final GameVariant variant;

  /// Fixed seed: the dust field must look identical on every launch, otherwise
  /// the menu backdrop changes between runs for no reason.
  final int seed;

  /// Play-space distance over which the gradient completes one full colour
  /// cycle. Long enough that a good run never sees it repeat.
  static const double _altitudeCycle = 6000;

  /// Number of discrete gradient steps per cycle. The shader is rebuilt only on
  /// a step change — 96 steps over 6000px is a rebuild every ~62px of climb.
  static const int _gradientSteps = 96;

  static const int _farCount = 26;
  static const int _nearCount = 14;

  final ui.Paint _gradientPaint = ui.Paint();
  final ui.Paint _farPaint =
      ui.Paint()
        ..strokeCap = ui.StrokeCap.round
        ..strokeWidth = 1.6
        ..color = Palette.textMuted.withValues(alpha: 0.18);
  final ui.Paint _nearPaint =
      ui.Paint()
        ..strokeCap = ui.StrokeCap.round
        ..strokeWidth = 2.6
        ..color = Palette.textMuted.withValues(alpha: 0.28);

  late final Float32List _farBase;
  late final Float32List _nearBase;
  late final Float32List _farDrawn;
  late final Float32List _nearDrawn;

  int _gradientStep = -1;

  @override
  Future<void> onLoad() async {
    final rng = Random(seed);
    _farBase = _scatter(rng, _farCount);
    _nearBase = _scatter(rng, _nearCount);
    _farDrawn = Float32List(_farCount * 2);
    _nearDrawn = Float32List(_nearCount * 2);
    _rebuildGradient(0);
  }

  static Float32List _scatter(Random rng, int count) {
    final points = Float32List(count * 2);
    for (var i = 0; i < count; i++) {
      points[i * 2] = rng.nextDouble() * gameWidth;
      points[i * 2 + 1] = rng.nextDouble() * gameHeight;
    }
    return points;
  }

  void _rebuildGradient(int step) {
    _gradientStep = step;
    // Cosine so the cycle has no seam where it wraps.
    final wave = (1 - cos(step / _gradientSteps * 2 * pi)) / 2;
    final top =
        ui.Color.lerp(
          variant.config.backgroundTop,
          variant.config.backgroundBottom,
          wave * 0.55,
        )!;
    final bottom =
        ui.Color.lerp(
          variant.config.backgroundBottom,
          variant.config.backgroundTop,
          wave * 0.35,
        )!;
    _gradientPaint.shader = ui.Gradient.linear(
      ui.Offset.zero,
      const ui.Offset(0, gameHeight),
      [top, bottom],
    );
  }

  void _project(
    Float32List base,
    Float32List out,
    double altitude,
    double factor,
  ) {
    for (var i = 0; i < out.length; i += 2) {
      out[i] = base[i];
      // Climbing pushes the dust down the screen; wrapping keeps it endless.
      out[i + 1] = (base[i + 1] + altitude * factor) % gameHeight;
    }
  }

  @override
  void render(ui.Canvas canvas) {
    final altitude = game.world.altitude;

    final step =
        (altitude / _altitudeCycle * _gradientSteps).floor() % _gradientSteps;
    if (step != _gradientStep) {
      _rebuildGradient(step);
    }
    canvas.drawRect(
      const ui.Rect.fromLTWH(0, 0, gameWidth, gameHeight),
      _gradientPaint,
    );

    _project(_farBase, _farDrawn, altitude, 0.12);
    _project(_nearBase, _nearDrawn, altitude, 0.30);
    canvas.drawRawPoints(ui.PointMode.points, _farDrawn, _farPaint);
    canvas.drawRawPoints(ui.PointMode.points, _nearDrawn, _nearPaint);
    _paintMotifs(canvas, altitude);
  }

  void _paintMotifs(ui.Canvas canvas, double altitude) {
    final paint =
        ui.Paint()
          ..color = variant.color(1).withValues(alpha: 0.075)
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = 1.5;
    for (var i = 0; i < 6; i++) {
      final x = 42.0 + (i * 79) % 330;
      final y = (90.0 + i * 137 + altitude * 0.08) % gameHeight;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(i * 0.55 + altitude * 0.0002);
      switch (variant.config.backgroundStyle) {
        case BackgroundStyle.neon:
          canvas.drawCircle(ui.Offset.zero, 12, paint);
        case BackgroundStyle.orchard:
        case BackgroundStyle.forest:
          canvas.drawOval(const ui.Rect.fromLTWH(-13, -6, 26, 12), paint);
          canvas.drawLine(
            const ui.Offset(0, -5),
            const ui.Offset(7, -15),
            paint,
          );
        case BackgroundStyle.geometry:
          canvas.drawPath(
            ui.Path()
              ..moveTo(0, -14)
              ..lineTo(13, 10)
              ..lineTo(-13, 10)
              ..close(),
            paint,
          );
        case BackgroundStyle.candyland:
          canvas.drawCircle(ui.Offset.zero, 10, paint);
          canvas.drawLine(
            const ui.Offset(8, 8),
            const ui.Offset(17, 17),
            paint,
          );
        case BackgroundStyle.crystal:
          canvas.drawPath(
            ui.Path()
              ..moveTo(0, -15)
              ..lineTo(11, 0)
              ..lineTo(0, 15)
              ..lineTo(-11, 0)
              ..close(),
            paint,
          );
        case BackgroundStyle.space:
          canvas.drawCircle(ui.Offset.zero, 8, paint);
          canvas.drawOval(const ui.Rect.fromLTWH(-17, -5, 34, 10), paint);
      }
      canvas.restore();
    }
  }
}
