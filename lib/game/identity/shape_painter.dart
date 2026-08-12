import 'dart:math';
import 'dart:ui';

import '../../app/palette.dart';

/// Four high-contrast silhouettes used by Shape Fun.
abstract final class ShapePainter {
  static void paint(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required int identityIndex,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final paint = Paint()..color = Palette.of(identityIndex);
    switch (identityIndex % Palette.game.length) {
      case 0:
        canvas.drawCircle(Offset.zero, radius, paint);
      case 1:
        canvas.drawPath(_regularPolygon(3, radius, -pi / 2), paint);
      case 2:
        canvas.save();
        canvas.rotate(pi / 4);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCircle(center: Offset.zero, radius: radius * 0.78),
            Radius.circular(radius * 0.12),
          ),
          paint,
        );
        canvas.restore();
      case 3:
        canvas.drawPath(_star(radius), paint);
    }
    canvas.restore();
  }

  static Path _regularPolygon(int sides, double radius, double rotation) {
    final path = Path();
    for (var i = 0; i < sides; i++) {
      final angle = rotation + i * 2 * pi / sides;
      final point = Offset(cos(angle) * radius, sin(angle) * radius);
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  static Path _star(double radius) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? radius : radius * 0.44;
      final angle = -pi / 2 + i * pi / 5;
      final point = Offset(cos(angle) * r, sin(angle) * r);
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }
}
