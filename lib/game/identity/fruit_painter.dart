import 'dart:math';
import 'dart:ui';

import '../../app/palette.dart';

/// Compact, deterministic fruit glyphs used during live gameplay.
///
/// These intentionally use simple silhouettes: obstacle marks can be only a
/// dozen pixels wide and must remain recognizable while rotating quickly.
abstract final class FruitPainter {
  static const Color _leaf = Color(0xFF7ED957);
  static const Color _leafDark = Color(0xFF3E9B4F);

  static void paint(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required int identityIndex,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    switch (identityIndex % Palette.game.length) {
      case 0:
        _strawberry(canvas, radius);
        break;
      case 1:
        _blueberry(canvas, radius);
        break;
      case 2:
        _lemon(canvas, radius);
        break;
      case 3:
        _grapes(canvas, radius);
        break;
    }
    canvas.restore();
  }

  static void _strawberry(Canvas canvas, double r) {
    final body =
        Path()
          ..moveTo(0, r)
          ..cubicTo(
            -r * 0.22,
            r * 0.72,
            -r * 0.88,
            r * 0.22,
            -r * 0.72,
            -r * 0.35,
          )
          ..cubicTo(-r * 0.58, -r * 0.82, -r * 0.12, -r * 0.78, 0, -r * 0.48)
          ..cubicTo(
            r * 0.12,
            -r * 0.78,
            r * 0.58,
            -r * 0.82,
            r * 0.72,
            -r * 0.35,
          )
          ..cubicTo(r * 0.88, r * 0.22, r * 0.22, r * 0.72, 0, r)
          ..close();
    canvas.drawPath(body, Paint()..color = Palette.game[0]);
    final leafPaint = Paint()..color = _leaf;
    for (var i = 0; i < 3; i++) {
      canvas.save();
      canvas.rotate((i - 1) * 0.75);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, -r * 0.55),
          width: r * 0.42,
          height: r * 0.72,
        ),
        leafPaint,
      );
      canvas.restore();
    }
    final seed = Paint()..color = const Color(0xFFFFE082);
    for (final point in const [
      Offset(-0.28, -0.12),
      Offset(0.26, -0.08),
      Offset(-0.18, 0.30),
      Offset(0.20, 0.38),
    ]) {
      canvas.drawCircle(Offset(point.dx * r, point.dy * r), r * 0.055, seed);
    }
  }

  static void _blueberry(Canvas canvas, double r) {
    canvas.drawCircle(Offset.zero, r * 0.82, Paint()..color = Palette.game[1]);
    canvas.drawCircle(
      Offset(-r * 0.25, -r * 0.27),
      r * 0.18,
      Paint()..color = const Color(0xFFB9F6FF).withValues(alpha: 0.65),
    );
    final crown = Path();
    for (var i = 0; i < 10; i++) {
      final angle = -pi / 2 + i * pi / 5;
      final distance = i.isEven ? r * 0.27 : r * 0.12;
      final point = Offset(
        cos(angle) * distance,
        sin(angle) * distance - r * 0.52,
      );
      if (i == 0) {
        crown.moveTo(point.dx, point.dy);
      } else {
        crown.lineTo(point.dx, point.dy);
      }
    }
    crown.close();
    canvas.drawPath(crown, Paint()..color = const Color(0xFF2454A6));
  }

  static void _lemon(Canvas canvas, double r) {
    canvas.save();
    canvas.rotate(-0.28);
    final body =
        Path()
          ..moveTo(-r, 0)
          ..cubicTo(-r * 0.72, -r * 0.72, r * 0.72, -r * 0.72, r, 0)
          ..cubicTo(r * 0.72, r * 0.72, -r * 0.72, r * 0.72, -r, 0)
          ..close();
    canvas.drawPath(body, Paint()..color = Palette.game[2]);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(r * 0.48, -r * 0.52),
        width: r * 0.65,
        height: r * 0.34,
      ),
      Paint()..color = _leaf,
    );
    canvas.restore();
  }

  static void _grapes(Canvas canvas, double r) {
    final grape = Paint()..color = Palette.game[3];
    const points = [
      Offset(-0.35, -0.32),
      Offset(0.05, -0.38),
      Offset(0.40, -0.22),
      Offset(-0.25, 0.08),
      Offset(0.20, 0.05),
      Offset(0, 0.45),
    ];
    for (final point in points) {
      canvas.drawCircle(Offset(point.dx * r, point.dy * r), r * 0.34, grape);
    }
    canvas.drawLine(
      Offset(0, -r * 0.55),
      Offset(r * 0.12, -r * 0.92),
      Paint()
        ..color = _leafDark
        ..strokeWidth = max(1.0, r * 0.16)
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(r * 0.34, -r * 0.72),
        width: r * 0.7,
        height: r * 0.34,
      ),
      Paint()..color = _leaf,
    );
  }
}
