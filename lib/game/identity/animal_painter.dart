import 'dart:math';
import 'dart:ui';

import '../../app/palette.dart';

/// Friendly fox, cat, chick and panda faces with distinct outer silhouettes.
abstract final class AnimalPainter {
  static const _ink = Color(0xFF171526);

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
    final body = Paint()..color = color;

    if (index == 0 || index == 1) {
      final ears =
          Path()
            ..moveTo(-radius * .76, -radius * .38)
            ..lineTo(-radius * .58, -radius)
            ..lineTo(-radius * .16, -radius * .62)
            ..moveTo(radius * .76, -radius * .38)
            ..lineTo(radius * .58, -radius)
            ..lineTo(radius * .16, -radius * .62)
            ..close();
      canvas.drawPath(ears, body);
    } else if (index == 3) {
      canvas.drawCircle(
        Offset(-radius * .58, -radius * .62),
        radius * .34,
        body,
      );
      canvas.drawCircle(
        Offset(radius * .58, -radius * .62),
        radius * .34,
        body,
      );
    } else {
      final tuft =
          Path()
            ..moveTo(-radius * .28, -radius * .7)
            ..lineTo(0, -radius * 1.04)
            ..lineTo(radius * .18, -radius * .68)
            ..close();
      canvas.drawPath(tuft, body);
    }

    canvas.drawCircle(Offset.zero, radius * .82, body);
    final eye = Paint()..color = _ink;
    if (index == 3) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(-radius * .3, -radius * .12),
          width: radius * .42,
          height: radius * .55,
        ),
        eye,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(radius * .3, -radius * .12),
          width: radius * .42,
          height: radius * .55,
        ),
        eye,
      );
    }
    canvas.drawCircle(
      Offset(-radius * .28, -radius * .12),
      max(1, radius * .09),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    canvas.drawCircle(
      Offset(radius * .28, -radius * .12),
      max(1, radius * .09),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    final nose =
        index == 2
            ? (Path()
              ..moveTo(-radius * .18, radius * .12)
              ..lineTo(radius * .3, radius * .2)
              ..lineTo(-radius * .18, radius * .32)
              ..close())
            : (Path()
              ..moveTo(-radius * .12, radius * .14)
              ..lineTo(radius * .12, radius * .14)
              ..lineTo(0, radius * .3)
              ..close());
    canvas.drawPath(
      nose,
      Paint()..color = index == 2 ? const Color(0xFFFF8A00) : _ink,
    );
    canvas.restore();
  }
}
