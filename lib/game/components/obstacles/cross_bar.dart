import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../../app/game_variant.dart';
import '../../../logic/collision.dart';
import '../../../logic/constants.dart';
import '../../identity/identity_painter.dart';
import 'obstacle.dart';

/// A rotating plus of coloured bars arranged *around* a hollow hub.
///
/// The hub is the whole design of this family. The player climbs the centre of
/// the column, so bars that met in the middle would make every spawn a wall:
/// with four arms, two of them are always within 45° of vertical, and at the
/// meeting point a mismatched arm is unavoidable. [_hubRadius] keeps a pocket
/// open there that is wider than the player plus the bar half-width, so the
/// pinwheel always has a moment — arms at the diagonal — when the whole centre
/// column is clear. That is the timing window the obstacle is asking the player
/// to find.
///
/// Collision is a capsule per arm, drawn here with a round cap of exactly the
/// same half-width, so the picture and the hit test are the same shape rather
/// than merely similar.
class CrossBar extends ObstacleComponent {
  CrossBar({
    required super.config,
    required super.position,
    super.variant,
    required Random rng,
  }) {
    segmentColors = buildSegmentColors(config.segments, rng);
  }

  /// Half the thickness of a bar. Matches the ring stroke so the two families
  /// read as the same material.
  static const double armHalfWidth = obstacleStrokeWidth / 2;

  /// Clearance the hub pocket keeps beyond what the player strictly needs, so
  /// threading the diagonal window is a skill check and not a pixel check.
  static const double _hubClearance = 8;

  double rotation = 0;

  final Paint _paint =
      obstacleStrokePaint()
        ..strokeWidth = armHalfWidth * 2
        ..strokeCap = StrokeCap.round;

  /// Inner end of every arm. The `max` is the guarantee: at the smallest radius
  /// the director can ask for, the pocket is still wider than the player.
  double get _hubRadius =>
      max(config.radius * 0.4, armHalfWidth + playerRadius + _hubClearance);

  @override
  double get halfHeight => config.radius + armHalfWidth;

  @override
  void update(double dt) => rotation += config.rotationSpeed * dt;

  @override
  bool kills(Vector2 playerCenter, double playerRadius, int playerColorIndex) {
    return crossBarKills(
      dx: playerCenter.x - position.x,
      dy: playerCenter.y - position.y,
      playerColorIndex: playerColorIndex,
      segmentColors: segmentColors,
      armLength: config.radius,
      armHalfWidth: armHalfWidth,
      armInnerRadius: _hubRadius,
      rotation: rotation,
      playerRadius: playerRadius,
    );
  }

  @override
  void render(Canvas canvas) {
    final inner = _hubRadius;
    final step = 2 * pi / segmentColors.length;
    for (var i = 0; i < segmentColors.length; i++) {
      final angle = rotation + i * step;
      final ax = cos(angle);
      final ay = sin(angle);
      _paint.color = variant.color(segmentColors[i]);
      canvas.drawLine(
        Offset(inner * ax, inner * ay),
        Offset(config.radius * ax, config.radius * ay),
        _paint,
      );
      if (variant.config.paintsIdentityGlyph || showColorSymbols) {
        IdentityPainter.paint(
          canvas,
          variant: variant,
          center: Offset(
            (inner + config.radius) * 0.5 * ax,
            (inner + config.radius) * 0.5 * ay,
          ),
          radius: armHalfWidth * 0.92,
          identityIndex: segmentColors[i],
        );
      }
    }
  }
}
