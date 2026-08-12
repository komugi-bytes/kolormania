import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../logic/collision.dart';
import '../../../logic/constants.dart';
import '../../../logic/difficulty.dart';
import 'obstacle.dart';

/// A ring hanging from a pivot above it, swinging instead of spinning.
///
/// It reuses `ringKills` untouched and supplies the current centre offset, per
/// design §7 — the family is a motion, not new collision maths. The ring is
/// rigid on its arm, so its sections rock through the same angle the arm does.
///
/// **Why the arm length is derived rather than tuned.** `config.amplitude` is
/// radians of swing to either side, and the swing is the only thing making this
/// obstacle passable: rocking through less than a section's worth of angle
/// cannot be relied on to bring the player's colour to the bottom of the ring.
/// So the arm is solved backwards from the requirement that at full swing the
/// ring clears the player's column completely ([_clearance]), which turns "wait
/// for the ring to swing aside" into a guaranteed opening at every amplitude and
/// radius the director can ask for. Picking a fixed arm instead would leave the
/// widest-radius, narrowest-amplitude combination permanently overlapping the
/// climb column — an impossible spawn, which §6 forbids.
class PendulumRing extends ObstacleComponent {
  PendulumRing({
    required SpawnConfig config,
    required Vector2 position,
    required Random rng,
    super.variant,
  }) : swing = min(
         max(config.amplitude ?? _fallbackSwing, _minSwing),
         _maxSwing,
       ),
       super(config: config, position: position) {
    segmentColors = buildSegmentColors(config.segments, rng);
  }

  /// Used only if a director hands over a pendulum with no amplitude.
  static const double _fallbackSwing = 0.6;

  /// Below this the derived arm grows without bound; above it the ring would
  /// swing past the wall of the column.
  static const double _minSwing = 0.25;
  static const double _maxSwing = 1.2;

  /// Extra px the ring's near edge keeps clear of the player at full swing, so
  /// threading the opening is not a pixel-perfect ask.
  static const double _clearance = 14;

  /// Swings per second scale with the rotation lever, so the family keeps
  /// ramping with the rest of the curve instead of staying flat forever.
  static const double _swingRateFactor = 1.3;

  /// Radians to either side of hanging straight down.
  final double swing;

  /// Current arm angle, in radians from vertical. Also the ring's own rotation,
  /// because the arm is rigid.
  double swingAngle = 0;

  double _phase = 0;

  final Paint _paint = obstacleStrokePaint();

  /// Horizontal travel at full swing: enough for the whole ring, plus the
  /// player's own radius, to leave the centre column.
  double get _peakSweep =>
      config.radius + obstacleStrokeWidth / 2 + playerRadius + _clearance;

  double get armLength => _peakSweep / sin(swing);

  /// The ring rises as it swings out and never falls below the spawn point, but
  /// the extent is reported symmetrically — culling and the world's cheap
  /// vertical reject both want one conservative number.
  @override
  double get halfHeight =>
      config.radius + obstacleStrokeWidth / 2 + armLength * (1 - cos(swing));

  @override
  void update(double dt) {
    _phase += config.rotationSpeed.abs() * _swingRateFactor * dt;
    swingAngle = swing * sin(_phase);
    final arm = armLength;
    offsetX = arm * sin(swingAngle);
    // The pivot sits [armLength] directly above the spawn point, so the ring is
    // exactly on it at rest and can only ever travel upwards from there.
    offsetY = arm * (cos(swingAngle) - 1);
  }

  @override
  bool kills(Vector2 playerCenter, double playerRadius, int playerColorIndex) {
    return ringKills(
      dx: playerCenter.x - position.x - offsetX,
      dy: playerCenter.y - position.y - offsetY,
      playerColorIndex: playerColorIndex,
      segmentColors: segmentColors,
      ringRadius: config.radius,
      rotation: swingAngle,
      playerRadius: playerRadius,
    );
  }

  @override
  void render(Canvas canvas) {
    paintRingArcs(
      canvas,
      center: Offset(offsetX, offsetY),
      radius: config.radius,
      rotation: swingAngle,
      segmentColors: segmentColors,
      paint: _paint,
      variant: variant,
      showColorSymbols: showColorSymbols,
    );
  }
}
