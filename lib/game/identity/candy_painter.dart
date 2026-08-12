import 'dart:math';
import 'dart:ui';

import '../../app/palette.dart';

/// Compact candy silhouettes designed to stay legible on moving obstacles.
abstract final class CandyPainter {
  static void paint(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required int identityIndex,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final color = Palette.of(identityIndex);
    final paint = Paint()..color = color;
    switch (identityIndex % Palette.game.length) {
      case 0:
        _lollipop(canvas, radius, paint);
      case 1:
        _donut(canvas, radius, paint);
      case 2:
        _gummy(canvas, radius, paint);
      case 3:
        _wrapped(canvas, radius, paint);
    }
    canvas.restore();
  }

  static void _lollipop(Canvas canvas, double r, Paint paint) {
    canvas.drawLine(
      Offset(r * 0.24, r * 0.18),
      Offset(r * 0.72, r),
      Paint()
        ..color = const Color(0xFFF7E9D0)
        ..strokeWidth = max(1, r * 0.22)
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(Offset(-r * 0.14, -r * 0.16), r * 0.72, paint);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(-r * 0.14, -r * 0.16), radius: r * 0.43),
      -pi / 2,
      pi * 1.45,
      false,
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1, r * 0.13),
    );
  }

  static void _donut(Canvas canvas, double r, Paint paint) {
    canvas.drawCircle(Offset.zero, r * 0.9, paint);
    canvas.drawCircle(
      Offset.zero,
      r * 0.32,
      Paint()..color = const Color(0xFF0B0B12),
    );
    final sprinkle =
        Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.8);
    for (final angle in const [0.3, 2.2, 3.8, 5.2]) {
      canvas.drawCircle(
        Offset.fromDirection(angle, r * 0.58),
        max(0.8, r * 0.07),
        sprinkle,
      );
    }
  }

  static void _gummy(Canvas canvas, double r, Paint paint) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: r * 1.5, height: r * 1.7),
        Radius.circular(r * 0.38),
      ),
      paint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-r * 0.22, -r * 0.34),
        width: r * 0.34,
        height: r * 0.5,
      ),
      Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.35),
    );
  }

  static void _wrapped(Canvas canvas, double r, Paint paint) {
    final wrapper =
        Path()
          ..moveTo(-r * 0.58, -r * 0.5)
          ..lineTo(-r, -r * 0.78)
          ..lineTo(-r * 0.9, 0)
          ..lineTo(-r, r * 0.78)
          ..lineTo(-r * 0.58, r * 0.5)
          ..close()
          ..moveTo(r * 0.58, -r * 0.5)
          ..lineTo(r, -r * 0.78)
          ..lineTo(r * 0.9, 0)
          ..lineTo(r, r * 0.78)
          ..lineTo(r * 0.58, r * 0.5)
          ..close();
    canvas.drawPath(wrapper, paint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: r * 1.35, height: r * 1.2),
        Radius.circular(r * 0.4),
      ),
      paint,
    );
  }
}
