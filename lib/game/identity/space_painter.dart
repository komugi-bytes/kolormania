import 'dart:math';
import 'dart:ui';

import '../../app/palette.dart';

/// Planet, rocket, star and astronaut-helmet identities for Space Fun.
abstract final class SpacePainter {
  static void paint(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required int identityIndex,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final index = identityIndex % Palette.game.length;
    final color = Palette.of(index);
    final paint = Paint()..color = color;
    switch (index) {
      case 0:
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: radius * 2.15,
            height: radius * .7,
          ),
          Paint()
            ..color = color.withValues(alpha: .65)
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(1, radius * .2),
        );
        canvas.drawCircle(Offset.zero, radius * .68, paint);
      case 1:
        final rocket =
            Path()
              ..moveTo(0, -radius)
              ..cubicTo(
                radius * .65,
                -radius * .5,
                radius * .55,
                radius * .45,
                0,
                radius * .66,
              )
              ..cubicTo(
                -radius * .55,
                radius * .45,
                -radius * .65,
                -radius * .5,
                0,
                -radius,
              )
              ..close();
        canvas.drawPath(rocket, paint);
        canvas.drawCircle(
          Offset(0, -radius * .18),
          radius * .22,
          Paint()..color = const Color(0xFF0B0B12),
        );
        canvas.drawPath(
          Path()
            ..moveTo(-radius * .24, radius * .55)
            ..lineTo(0, radius)
            ..lineTo(radius * .24, radius * .55)
            ..close(),
          Paint()..color = const Color(0xFFFFE14D),
        );
      case 2:
        final star = Path();
        for (var i = 0; i < 10; i++) {
          final r = i.isEven ? radius : radius * .43;
          final a = -pi / 2 + i * pi / 5;
          final p = Offset(cos(a) * r, sin(a) * r);
          i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(star..close(), paint);
      case 3:
        canvas.drawCircle(Offset(0, -radius * .08), radius * .8, paint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(0, radius * .55),
              width: radius * 1.55,
              height: radius * .55,
            ),
            Radius.circular(radius * .2),
          ),
          paint,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, -radius * .12),
            width: radius * 1.12,
            height: radius * .86,
          ),
          Paint()..color = const Color(0xFF171526),
        );
        canvas.drawCircle(
          Offset(-radius * .24, -radius * .3),
          radius * .12,
          Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: .65),
        );
    }
    canvas.restore();
  }
}
