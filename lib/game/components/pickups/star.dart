import 'dart:math';
import 'dart:ui';

import '../../../app/palette.dart';
import '../../../app/game_variant.dart';
import '../../../logic/constants.dart';
import '../../identity/fruit_painter.dart';
import '../../identity/candy_painter.dart';
import '../../identity/gem_painter.dart';
import 'pickup.dart';

/// The soft-currency pickup, one per obstacle gap.
///
/// Always amber — the one gameplay colour the chrome is also allowed to use, so
/// the star reads as *currency* rather than as a colour the ball might need to
/// match. Giving it the current colour of anything would be actively
/// misleading, since touching it changes nothing about the player's colour.
///
/// The planner puts it below the switcher on purpose, so it never interrupts the
/// colour-reading window in front of an obstacle (§7).
class Star extends PickupComponent {
  Star({
    required super.position,
    this.variant = GameVariant.colorFun,
    this.identityIndex = colorIndex,
  }) : super(radius: starRadius);

  final GameVariant variant;
  final int identityIndex;

  /// Amber. Indexed rather than hard-coded so a palette change carries.
  static const int colorIndex = 2;

  static const int _points = 5;

  /// Waist of the star as a fraction of its radius. 0.42 is close to the golden
  /// ratio construction of a pentagram and is what makes it read as a star
  /// rather than a cog.
  static const double _innerFactor = 0.42;

  static const double _spinRate = 1.1;

  @override
  PickupKind get kind => PickupKind.star;

  final Paint _paint = Paint()..isAntiAlias = true;

  final Paint _glowPaint =
      Paint()
        ..isAntiAlias = true
        ..color = Palette.of(colorIndex).withValues(alpha: 0.18);

  @override
  void render(Canvas canvas) {
    // Breathes rather than blinks: a pickup that flashes competes with the
    // obstacles for attention, and the obstacles must always win.
    final pulse = 1 + 0.08 * sin(elapsed * 3.2);

    canvas.save();
    canvas.rotate(elapsed * _spinRate);
    final collectibleColor =
        variant.config.collectibleStyle == CollectibleStyle.diamond
            ? variant.color(identityIndex)
            : variant.color(colorIndex);
    _paint.color = collectibleColor;
    _glowPaint.color = collectibleColor.withValues(alpha: 0.18);
    canvas.drawCircle(Offset.zero, radius * 1.5, _glowPaint);
    _paintCollectible(canvas, radius * pulse);
    canvas.restore();
  }

  void _paintCollectible(Canvas canvas, double r) {
    switch (variant.config.collectibleStyle) {
      case CollectibleStyle.star:
      case CollectibleStyle.energy:
        canvas.drawPath(_starPath(r), _paint);
      case CollectibleStyle.fruit:
        FruitPainter.paint(
          canvas,
          center: Offset.zero,
          radius: r,
          identityIndex: identityIndex,
        );
      case CollectibleStyle.shape:
        canvas.drawPath(
          Path()
            ..moveTo(0, -r)
            ..lineTo(r, r * .75)
            ..lineTo(-r, r * .75)
            ..close(),
          _paint,
        );
      case CollectibleStyle.candy:
        CandyPainter.paint(
          canvas,
          center: Offset.zero,
          radius: r,
          identityIndex: identityIndex,
        );
      case CollectibleStyle.paw:
        canvas.drawCircle(Offset(0, r * .28), r * .55, _paint);
        for (final x in [-.65, -.22, .22, .65]) {
          canvas.drawCircle(
            Offset(r * x, -r * .55 + r * x.abs() * .18),
            r * .25,
            _paint,
          );
        }
      case CollectibleStyle.diamond:
        GemPainter.paint(
          canvas,
          center: Offset.zero,
          radius: r,
          identityIndex: identityIndex,
        );
    }
  }

  Path _starPath(double outer) {
    final inner = outer * _innerFactor;
    final step = pi / _points;
    // Start at -pi/2 so a point faces up; y grows downwards in play space.
    var angle = -pi / 2;
    final path = Path()..moveTo(outer * cos(angle), outer * sin(angle));
    for (var i = 1; i < _points * 2; i++) {
      angle += step;
      final r = i.isEven ? outer : inner;
      path.lineTo(r * cos(angle), r * sin(angle));
    }
    return path..close();
  }
}
