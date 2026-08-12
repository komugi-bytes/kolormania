import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../app/palette.dart';
import '../../app/game_variant.dart';
import '../../data/skins.dart';
import '../../logic/constants.dart';
import '../identity/identity_painter.dart';
import 'trail.dart';

/// The ball.
///
/// Vertical only, by design — see docs/GAME_DESIGN.md §2. Adding lateral
/// control changes the genre, so this component deliberately exposes no way to
/// move sideways.
class Player extends PositionComponent {
  Player({
    required super.position,
    required this.colorIndex,
    this.variant = GameVariant.colorFun,
    Random? rng,
  }) : _rng = rng ?? Random(),
       super(
         size: Vector2.all(playerRadius * 2),
         anchor: Anchor.center,
         priority: 10,
       );

  final Random _rng;
  final GameVariant variant;
  bool showColorSymbols = false;
  bool packShieldActive = false;

  /// Which of the four gameplay colors the ball currently is. The logic layer
  /// speaks in indices; [Palette] is the only place this becomes a `Color`.
  int colorIndex;

  double velocityY = 0;

  /// Set by the world when the equipped skin changes. Defaults to the skin that
  /// is owned from first launch so the component is never in a null state.
  Skin skin = defaultSkin;

  /// World-space trail, wired up by the world. Null when the equipped skin has
  /// no trail, which is also the cheap path.
  Trail? trail;

  double _orbitAngle = 0;

  final Paint _bodyPaint = Paint();
  final Paint _glowPaint = Paint();
  final Paint _orbitPaint = Paint()..style = PaintingStyle.stroke;
  final Paint _shieldPaint =
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;

  /// Assigns velocity instead of adding to it, so a rapid double tap can never
  /// stack into a super jump. See docs/GAME_DESIGN.md §8.
  void jump() => velocityY = jumpImpulse;

  /// Picks a *different* color index, uniformly among the other three. The
  /// switcher would be meaningless if it could no-op.
  void changeColor() {
    final pick = _rng.nextInt(colorCount - 1);
    colorIndex = pick >= colorIndex ? pick + 1 : pick;
  }

  /// Puts the ball back into its start-of-run state without reallocating it.
  void reset(Vector2 startPosition, int startColorIndex) {
    position.setFrom(startPosition);
    velocityY = 0;
    colorIndex = startColorIndex;
    _orbitAngle = 0;
  }

  @override
  void update(double dt) {
    // Clamped again here (the game clamps too) so the component is still safe
    // when driven directly from a unit test.
    final step = dt > maxFrameDt ? maxFrameDt : dt;
    velocityY += gravity * step;
    position.y += velocityY * step;
    _orbitAngle += step * 2.4;

    if (skin.style == SkinStyle.trail) {
      trail?.emit(position, variant.color(colorIndex), playerRadius * 0.8);
    }
  }

  @override
  void render(Canvas canvas) {
    final center = Offset(playerRadius, playerRadius);
    final color = variant.color(colorIndex);

    switch (skin.style) {
      case SkinStyle.glow:
        _glowPaint
          ..color = color.withValues(alpha: 0.55)
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            playerRadius * skin.intensity,
          );
        canvas.drawCircle(center, playerRadius, _glowPaint);
      case SkinStyle.orbit:
        _orbitPaint
          ..color = variant.color((colorIndex + 1) % colorCount)
          ..strokeWidth = 2.5;
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: playerRadius * 1.8),
          _orbitAngle,
          pi,
          false,
          _orbitPaint,
        );
      case SkinStyle.plain:
      case SkinStyle.trail:
        break;
    }

    if (packShieldActive) {
      _shieldPaint.color = variant.color(1).withValues(alpha: .82);
      canvas.drawCircle(center, playerRadius * 1.65, _shieldPaint);
      _shieldPaint.color = variant.color(1).withValues(alpha: .18);
      _shieldPaint.strokeWidth = 6;
      canvas.drawCircle(center, playerRadius * 1.65, _shieldPaint);
      _shieldPaint.strokeWidth = 3;
    }

    if (variant.config.paintsIdentityGlyph || showColorSymbols) {
      IdentityPainter.paint(
        canvas,
        variant: variant,
        center: center,
        radius: playerRadius * 1.08,
        identityIndex: colorIndex,
      );
    } else {
      _bodyPaint.color = color;
      canvas.drawCircle(center, playerRadius, _bodyPaint);
    }
  }
}
