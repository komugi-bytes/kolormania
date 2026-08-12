import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../logic/collision.dart';
import '../../../logic/constants.dart';
import '../../../logic/difficulty.dart';
import 'obstacle.dart';

/// A ring that spins *and* slides up and down its own spawn point.
///
/// Like the pendulum this is a motion rather than new collision maths: it feeds
/// `ringKills` the current centre offset and nothing else changes. What it takes
/// away from the player is the ability to plan a jump against a fixed altitude —
/// the crossing they aimed at moves while they are in the air.
///
/// `config.amplitude` is **peak travel from the spawn position**, not
/// peak-to-peak (§7). The director caps it at 18–30px precisely so two adjacent
/// oscillators still leave a passable gap at the 240px spacing, and reading it
/// as peak-to-peak here would silently double the clearance the tuning assumes.
class OscillatingRing extends ObstacleComponent {
  OscillatingRing({
    required SpawnConfig config,
    required Vector2 position,
    required Random rng,
    super.variant,
  }) : amplitude = min(config.amplitude ?? _fallbackAmplitude, _maxAmplitude),
       super(config: config, position: position) {
    segmentColors = buildSegmentColors(config.segments, rng);
  }

  /// Used only if a director hands over an oscillator with no amplitude.
  static const double _fallbackAmplitude = 24;

  /// Hard ceiling matching the director's own cap, so a future tuning pass
  /// cannot widen the travel past the clearance the 240px gap was chosen for.
  static const double _maxAmplitude = 30;

  /// Slides per second, scaled off the rotation lever so the family ramps with
  /// the rest of the curve. Peak vertical speed stays under 50px/s — well below
  /// the player's ~195px/s climb, so the ring can never outrun them.
  static const double _slideRateFactor = 1.5;

  /// Peak vertical travel from the spawn point, in play-space units.
  final double amplitude;

  double rotation = 0;
  double _phase = 0;

  final Paint _paint = obstacleStrokePaint();

  @override
  double get halfHeight => config.radius + obstacleStrokeWidth / 2 + amplitude;

  @override
  void update(double dt) {
    rotation += config.rotationSpeed * dt;
    _phase += config.rotationSpeed.abs() * _slideRateFactor * dt;
    offsetY = amplitude * sin(_phase);
  }

  @override
  bool kills(Vector2 playerCenter, double playerRadius, int playerColorIndex) {
    return ringKills(
      dx: playerCenter.x - position.x,
      dy: playerCenter.y - position.y - offsetY,
      playerColorIndex: playerColorIndex,
      segmentColors: segmentColors,
      ringRadius: config.radius,
      rotation: rotation,
      playerRadius: playerRadius,
    );
  }

  @override
  void render(Canvas canvas) {
    paintRingArcs(
      canvas,
      center: Offset(0, offsetY),
      radius: config.radius,
      rotation: rotation,
      segmentColors: segmentColors,
      paint: _paint,
      variant: variant,
      showColorSymbols: showColorSymbols,
    );
  }
}
