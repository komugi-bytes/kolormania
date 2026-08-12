import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../logic/collision.dart';
import '../../../logic/constants.dart';
import 'obstacle.dart';

/// The classic four-arc ring: the family the whole game teaches itself with.
///
/// The player climbs the centre of the column, so they cross this ring twice —
/// once at its bottom and once at its top — and the arc under them at each
/// crossing is what decides the run. The hollow centre between the two
/// crossings is always safe, which is what makes the shape readable at a glance.
class CircleRing extends ObstacleComponent {
  CircleRing({
    required super.config,
    required super.position,
    super.variant,
    required Random rng,
  }) {
    segmentColors = buildSegmentColors(config.segments, rng);
  }

  double rotation = 0;

  final Paint _paint = obstacleStrokePaint();

  @override
  double get halfHeight => config.radius + obstacleStrokeWidth / 2;

  @override
  void update(double dt) => rotation += config.rotationSpeed * dt;

  @override
  bool kills(Vector2 playerCenter, double playerRadius, int playerColorIndex) {
    return ringKills(
      dx: playerCenter.x - position.x,
      dy: playerCenter.y - position.y,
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
      center: Offset.zero,
      radius: config.radius,
      rotation: rotation,
      segmentColors: segmentColors,
      paint: _paint,
      variant: variant,
      showColorSymbols: showColorSymbols,
    );
  }
}
