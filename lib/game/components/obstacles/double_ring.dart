import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../logic/collision.dart';
import '../../../logic/constants.dart';
import 'obstacle.dart';

/// Two concentric rings turning against each other.
///
/// The difficulty is not the extra geometry, it is that the player has to solve
/// two crossings whose answers change at different times: they cross the outer
/// band, wait in the corridor between the rings for the inner one to come round,
/// then cross that too. Counter-rotation is what stops the two rings from
/// locking into one pattern the player can treat as a single ring.
///
/// **This family owns its own size, and that is deliberate.** Everything the
/// player needs radial room for stacks up on one line — they always climb the
/// centre of the column — and the stack is: the outer band inflated by the
/// player, a corridor wide enough to hold station in, the inner band inflated by
/// the player, and a hollow centre wide enough to wait in. At the director's
/// floor of 58 units that does not fit; the corridor closes to nothing, and a
/// closed corridor means the player must match both rings *at the same instant*,
/// a coincidence they cannot steer. §6's "no configuration may be impossible"
/// outranks the radius lever, so [minOuterRadius] is a hard floor and
/// `config.radius` only takes effect above it. In practice this means the radius
/// lever does not apply to double rings — they are the one family that cannot
/// shrink.
///
/// [innerRadiusFactor] is the `0.6 · radius` from design §7, and is likewise a
/// nominal value: it applies whenever the geometry has room for it and is
/// clamped down when it does not.
class DoubleRing extends ObstacleComponent {
  DoubleRing({
    required super.config,
    required super.position,
    super.variant,
    required Random rng,
  }) {
    segmentColors = buildSegmentColors(config.segments, rng);
    innerSegmentColors = buildSegmentColors(config.segments, rng);
  }

  /// Nominal inner radius, per design §7. Reached whenever the geometry allows.
  static const double innerRadiusFactor = 0.6;

  /// The inner ring is drawn thinner than the outer one. It buys back some of
  /// the radial budget below, and it reads as "further away", which is what
  /// stops the two rings from blurring into one thick band at a glance.
  static const double innerStrokeFactor = 0.7;

  /// Clear radial space the player gets both between the rings and inside the
  /// inner one. They have to hold station in each while a ring comes round, and
  /// holding station means bobbing on small taps rather than standing still, so
  /// a corridor only as wide as the ball is not somewhere they can wait.
  static const double minPocket = 14;

  static const double innerStrokeWidth =
      obstacleStrokeWidth * innerStrokeFactor;

  /// The radial budget, added up: half the outer stroke, the player's radius,
  /// the corridor, the whole inflated inner band, and the hollow centre.
  static const double minOuterRadius =
      obstacleStrokeWidth / 2 +
      playerRadius +
      minPocket +
      (innerStrokeWidth + 2 * playerRadius) +
      minPocket;

  /// Sections of the inner ring. Independent of [segmentColors]; both lists
  /// carry every gameplay colour, so each band is passable on its own.
  late final List<int> innerSegmentColors;

  double rotation = 0;
  double innerRotation = 0;

  final Paint _paint = obstacleStrokePaint();

  double get outerRadius => max(config.radius, minOuterRadius);

  /// Largest inner radius that still leaves both pockets open.
  double get _maxInnerRadius =>
      outerRadius -
      obstacleStrokeWidth / 2 -
      playerRadius -
      minPocket -
      innerStrokeWidth / 2 -
      playerRadius;

  double get innerRadius =>
      min(outerRadius * innerRadiusFactor, _maxInnerRadius);

  /// Falls back to the documented ratio if a director ever hands over a config
  /// without one, so a missing field degrades to a correct-looking obstacle
  /// rather than a stationary inner ring.
  double get _innerSpeed =>
      config.secondaryRotationSpeed ?? -config.rotationSpeed * 0.75;

  @override
  double get halfHeight => outerRadius + obstacleStrokeWidth / 2;

  @override
  void update(double dt) {
    rotation += config.rotationSpeed * dt;
    innerRotation += _innerSpeed * dt;
  }

  @override
  bool kills(Vector2 playerCenter, double playerRadius, int playerColorIndex) {
    final dx = playerCenter.x - position.x;
    final dy = playerCenter.y - position.y;
    return ringKills(
          dx: dx,
          dy: dy,
          playerColorIndex: playerColorIndex,
          segmentColors: segmentColors,
          ringRadius: outerRadius,
          rotation: rotation,
          playerRadius: playerRadius,
        ) ||
        ringKills(
          dx: dx,
          dy: dy,
          playerColorIndex: playerColorIndex,
          segmentColors: innerSegmentColors,
          ringRadius: innerRadius,
          strokeWidth: innerStrokeWidth,
          rotation: innerRotation,
          playerRadius: playerRadius,
        );
  }

  @override
  void render(Canvas canvas) {
    _paint.strokeWidth = obstacleStrokeWidth;
    paintRingArcs(
      canvas,
      center: Offset.zero,
      radius: outerRadius,
      rotation: rotation,
      segmentColors: segmentColors,
      paint: _paint,
      variant: variant,
      showColorSymbols: showColorSymbols,
    );
    _paint.strokeWidth = innerStrokeWidth;
    paintRingArcs(
      canvas,
      center: Offset.zero,
      radius: innerRadius,
      rotation: innerRotation,
      segmentColors: innerSegmentColors,
      paint: _paint,
      variant: variant,
      showColorSymbols: showColorSymbols,
    );
  }
}
