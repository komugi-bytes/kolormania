import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../app/game_variant.dart';
import '../../../logic/collision.dart';
import '../../../logic/constants.dart';
import '../../identity/identity_painter.dart';
import 'obstacle.dart';

/// A rotating square frame with one colour per edge.
///
/// **Section convention (§6).** Rings start section 0 *at* local angle 0; a
/// square instead *centres* edge 0 on it — edge 0 is the one whose outward
/// normal points along local +x. Each edge is painted as the mitred quad between
/// the outer and inner squares, so the four edges meet exactly on the corner
/// diagonals. That is not a cosmetic choice: `squareFrameKills` assigns a corner
/// by angle, so a butt-capped or round-capped stroke would draw a boundary in a
/// different place from the one the hit test uses.
///
/// The director always hands this family `segments == 4`; the painter and the
/// hit test both generalise anyway, so an edge count from a future tuning pass
/// cannot silently desynchronise them.
class SquareRing extends ObstacleComponent {
  SquareRing({
    required super.config,
    required super.position,
    super.variant,
    required Random rng,
  }) {
    segmentColors = buildSegmentColors(config.segments, rng);
  }

  double rotation = 0;

  final Paint _paint = Paint()..isAntiAlias = true;

  /// Half the outer side length. The square's inscribed circle is the ring
  /// family's radius, so the two read as the same size class on screen.
  double get halfSide => config.radius;

  double get innerHalfSide => max(0, halfSide - obstacleStrokeWidth);

  /// The corners, not the edges, are the vertical extreme — and they arrive
  /// there at 45° of rotation, so the extent has to be the circumradius.
  @override
  double get halfHeight => halfSide * sqrt2;

  @override
  void update(double dt) => rotation += config.rotationSpeed * dt;

  @override
  bool kills(Vector2 playerCenter, double playerRadius, int playerColorIndex) {
    return squareFrameKills(
      dx: playerCenter.x - position.x,
      dy: playerCenter.y - position.y,
      playerColorIndex: playerColorIndex,
      segmentColors: segmentColors,
      halfSide: halfSide,
      rotation: rotation,
      playerRadius: playerRadius,
    );
  }

  @override
  void render(Canvas canvas) {
    final edges = segmentColors.length;
    final sector = 2 * pi / edges;
    // Corner distance, not edge distance: the quad's four points sit on the
    // circumcircles of the outer and inner squares.
    final outer = halfSide * sqrt2;
    final inner = innerHalfSide * sqrt2;

    for (var k = 0; k < edges; k++) {
      final start = rotation + k * sector - sector / 2;
      final end = start + sector;
      _paint.color = variant.color(segmentColors[k]);
      canvas.drawPath(
        Path()
          ..moveTo(outer * cos(start), outer * sin(start))
          ..lineTo(outer * cos(end), outer * sin(end))
          ..lineTo(inner * cos(end), inner * sin(end))
          ..lineTo(inner * cos(start), inner * sin(start))
          ..close(),
        _paint,
      );
      if (variant.config.paintsIdentityGlyph || showColorSymbols) {
        final middle = rotation + k * sector;
        IdentityPainter.paint(
          canvas,
          variant: variant,
          center: Offset.fromDirection(
            middle,
            halfSide - obstacleStrokeWidth / 2,
          ),
          radius: obstacleStrokeWidth * 0.46,
          identityIndex: segmentColors[k],
        );
      }
    }
  }
}
