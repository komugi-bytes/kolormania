import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../app/game_variant.dart';
import '../../../logic/constants.dart';
import '../../../logic/difficulty.dart';
import '../../identity/identity_painter.dart';

/// Base class for every obstacle family.
///
/// Obstacles own their motion and their rendering, but **not** their balance —
/// all numbers arrive via the [SpawnConfig] handed to the constructor by the
/// world. They also do not decide when the player dies in a general sense; they
/// answer one question, [kills], by delegating to `lib/logic/collision.dart`.
abstract class ObstacleComponent extends PositionComponent {
  ObstacleComponent({
    required this.config,
    required super.position,
    this.variant = GameVariant.colorFun,
  }) : super(anchor: Anchor.center);

  final SpawnConfig config;
  final GameVariant variant;
  bool showColorSymbols = false;

  ObstacleKind get kind => config.kind;

  /// Offset of the obstacle's *live* centre from [position].
  ///
  /// Zero for the families that only spin. [ObstacleKind.pendulum] and
  /// [ObstacleKind.oscillator] move instead of moving [position] itself, so the
  /// spawn point the planner chose stays the obstacle's identity for scoring,
  /// culling and gap accounting. Two doubles rather than a `Vector2` because the
  /// hit test reads them every frame for every live obstacle.
  double offsetX = 0;
  double offsetY = 0;

  /// Color index per section, ordered from local angle 0 counter-clockwise.
  /// Shuffled per instance at construction.
  late final List<int> segmentColors;

  /// Set once the player has passed above this obstacle; drives scoring and the
  /// clear sound so both fire exactly once.
  bool cleared = false;

  /// Vertical half-extent, used for culling and for validating spawn gaps.
  double get halfHeight;

  /// True iff the player circle at [playerCenter] is touching a section of this
  /// obstacle whose color differs from [playerColorIndex].
  ///
  /// Must be free of side effects — it is called every frame and, in tests,
  /// swept across whole trajectories.
  bool kills(Vector2 playerCenter, double playerRadius, int playerColorIndex);
}

/// Builds the per-section colour list for one obstacle.
///
/// `i % colorCount` *before* the shuffle is the fairness guarantee: every
/// gameplay colour appears at least once no matter how many sections the
/// director asks for. Without it a five-section spawn could omit the player's
/// colour entirely and be impossible to pass, which docs/GAME_DESIGN.md §6
/// forbids.
List<int> buildSegmentColors(int segments, Random rng) =>
    List<int>.generate(segments, (i) => i % colorCount)..shuffle(rng);

/// Paints [segmentColors] as equal arcs around [center].
///
/// Section 0 **starts** at `rotation` and each following one runs
/// counter-clockwise from there, which is exactly the frame `segmentIndexAt`
/// uses. Renderer and hit test must not drift apart here — a ring whose picture
/// and collision disagree is the single most player-hostile bug in this
/// codebase (§6).
void paintRingArcs(
  Canvas canvas, {
  required Offset center,
  required double radius,
  required double rotation,
  required List<int> segmentColors,
  required Paint paint,
  GameVariant variant = GameVariant.colorFun,
  bool showColorSymbols = false,
}) {
  final rect = Rect.fromCircle(center: center, radius: radius);
  final sweep = 2 * pi / segmentColors.length;
  for (var i = 0; i < segmentColors.length; i++) {
    paint.color = variant.color(segmentColors[i]);
    canvas.drawArc(rect, rotation + i * sweep, sweep, false, paint);
    if (variant.config.paintsIdentityGlyph || showColorSymbols) {
      final middle = rotation + (i + 0.5) * sweep;
      IdentityPainter.paint(
        canvas,
        variant: variant,
        center: Offset.fromDirection(middle, radius),
        radius: max(3.2, paint.strokeWidth * 0.46),
        identityIndex: segmentColors[i],
      );
    }
  }
}

/// The stroke paint every obstacle family draws with. One per component, reused
/// across frames — allocating a `Paint` in `render` costs a frame drop with six
/// obstacles on screen.
Paint obstacleStrokePaint() =>
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = obstacleStrokeWidth
      ..isAntiAlias = true;
