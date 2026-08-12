import 'dart:math';
import 'dart:ui';

import '../../app/palette.dart';

/// Faceted round, triangular, square and star-cut gemstones.
abstract final class GemPainter {
  static void paint(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required int identityIndex,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final index = identityIndex % Palette.game.length;
    final outer = _polygon(index, radius);
    final color = Palette.of(index);
    canvas.drawPath(outer, Paint()..color = color);
    final inner = _polygon(index, radius * .52);
    canvas.drawPath(
      inner,
      Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: .22),
    );
    final vertices =
        index == 0
            ? 8
            : index == 1
            ? 3
            : index == 2
            ? 4
            : 10;
    for (var i = 0; i < vertices; i++) {
      final angle = -pi / 2 + i * 2 * pi / vertices;
      canvas.drawLine(
        Offset.zero,
        Offset(cos(angle) * radius, sin(angle) * radius),
        Paint()
          ..color = const Color(0xFFFFFFFF).withValues(alpha: .32)
          ..strokeWidth = max(.7, radius * .06),
      );
    }
    canvas.restore();
  }

  static Path _polygon(int index, double r) {
    if (index == 0) {
      return Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r));
    }
    final count =
        index == 1
            ? 3
            : index == 2
            ? 4
            : 10;
    final path = Path();
    for (var i = 0; i < count; i++) {
      final distance = index == 3 && i.isOdd ? r * .44 : r;
      final angle = -pi / 2 + i * 2 * pi / count;
      final p = Offset(cos(angle) * distance, sin(angle) * distance);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }
}
