import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../app/game_variant.dart';
import '../../game/identity/identity_painter.dart';

class VariantMenuBackdrop extends StatelessWidget {
  const VariantMenuBackdrop({
    required this.variant,
    required this.clock,
    super.key,
  });

  final GameVariant variant;
  final Animation<double> clock;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _MenuBackdropPainter(variant: variant, clock: clock),
      size: Size.infinite,
    ),
  );
}

class VariantMenuHero extends StatelessWidget {
  const VariantMenuHero({
    required this.variant,
    required this.clock,
    this.height = 176,
    super.key,
  });

  final GameVariant variant;
  final Animation<double> clock;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: variant.displayName,
    child: RepaintBoundary(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _MenuHeroPainter(variant: variant, clock: clock),
        ),
      ),
    ),
  );
}

class _MenuBackdropPainter extends CustomPainter {
  _MenuBackdropPainter({required this.variant, required this.clock})
    : super(repaint: clock);

  final GameVariant variant;
  final Animation<double> clock;

  static const _anchors = [
    Offset(.12, .16),
    Offset(.86, .23),
    Offset(.18, .64),
    Offset(.82, .76),
    Offset(.52, .92),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final phase = clock.value * 2 * pi;
    final line =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = variant
              .color(variant.config.menu.accentIndex)
              .withValues(alpha: .1);
    final soft =
        Paint()
          ..style = PaintingStyle.fill
          ..color = variant.color(2).withValues(alpha: .055);

    switch (variant.config.menu.heroStyle) {
      case MenuHeroStyle.neonPortal:
        for (var i = 0; i < 7; i++) {
          final y = size.height * (.12 + i * .14);
          canvas.drawLine(Offset(0, y), Offset(size.width, y - 38), line);
        }
        for (final anchor in _anchors) {
          final center = Offset(
            anchor.dx * size.width,
            anchor.dy * size.height + sin(phase + anchor.dx * 8) * 12,
          );
          canvas.drawCircle(center, 24, line);
          canvas.drawCircle(center, 5, soft);
        }
      case MenuHeroStyle.orchardBasket:
        final branch = Path()..moveTo(-20, size.height * .18);
        branch.cubicTo(
          size.width * .24,
          size.height * .08,
          size.width * .7,
          size.height * .26,
          size.width + 20,
          size.height * .12,
        );
        canvas.drawPath(branch, line..strokeWidth = 5);
        for (final anchor in _anchors) {
          final center = Offset(
            anchor.dx * size.width,
            anchor.dy * size.height + sin(phase + anchor.dy * 9) * 8,
          );
          canvas.save();
          canvas.translate(center.dx, center.dy);
          canvas.rotate(anchor.dx * pi);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 28, height: 13),
            soft,
          );
          canvas.restore();
        }
      case MenuHeroStyle.blueprintPrism:
        line.strokeWidth = 1;
        for (var x = 0.0; x < size.width; x += 36) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
        }
        for (var y = 0.0; y < size.height; y += 36) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
        }
        canvas.drawCircle(
          Offset(size.width * .5, size.height * .42),
          size.width * .34,
          line..strokeWidth = 1.5,
        );
      case MenuHeroStyle.sugarWheel:
        for (var i = 0; i < _anchors.length; i++) {
          final anchor = _anchors[i];
          final radius = 18.0 + i * 7;
          final center = Offset(
            anchor.dx * size.width,
            anchor.dy * size.height + sin(phase + i) * 10,
          );
          canvas.drawCircle(center, radius, soft);
          canvas.drawCircle(center, radius, line);
        }
      case MenuHeroStyle.forestTotem:
        for (var layer = 0; layer < 3; layer++) {
          final path =
              Path()
                ..moveTo(0, size.height)
                ..lineTo(0, size.height * (.62 + layer * .08));
          for (var x = 0.0; x <= size.width; x += 48) {
            path.lineTo(
              x,
              size.height * (.56 + layer * .1) +
                  sin(x * .035 + phase * .18 + layer) * 24,
            );
          }
          path
            ..lineTo(size.width, size.height)
            ..close();
          canvas.drawPath(
            path,
            Paint()
              ..color = variant
                  .color(layer + 1)
                  .withValues(alpha: .025 + layer * .018),
          );
        }
      case MenuHeroStyle.crystalCrown:
        for (final anchor in _anchors) {
          final center = Offset(
            anchor.dx * size.width,
            anchor.dy * size.height + sin(phase + anchor.dx * 5) * 9,
          );
          final crystal =
              Path()
                ..moveTo(center.dx, center.dy - 24)
                ..lineTo(center.dx + 13, center.dy)
                ..lineTo(center.dx, center.dy + 24)
                ..lineTo(center.dx - 13, center.dy)
                ..close();
          canvas.drawPath(crystal, line);
          canvas.drawLine(
            Offset(center.dx, center.dy - 24),
            Offset(center.dx, center.dy + 24),
            line,
          );
        }
      case MenuHeroStyle.orbitalMission:
        for (var i = 0; i < 36; i++) {
          final x = ((i * 83) % 101) / 101 * size.width;
          final y = ((i * 47) % 97) / 97 * size.height;
          final pulse = .35 + .35 * sin(phase + i * .8).abs();
          canvas.drawCircle(
            Offset(x, y),
            i.isEven ? 1.2 : .7,
            Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: pulse),
          );
        }
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(size.width * .5, size.height * .88),
            width: size.width * 1.25,
            height: size.height * .42,
          ),
          pi,
          pi,
          false,
          line..strokeWidth = 2,
        );
    }
  }

  @override
  bool shouldRepaint(_MenuBackdropPainter oldDelegate) =>
      oldDelegate.variant != variant;
}

class _MenuHeroPainter extends CustomPainter {
  _MenuHeroPainter({required this.variant, required this.clock})
    : super(repaint: clock);

  final GameVariant variant;
  final Animation<double> clock;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final phase = clock.value * 2 * pi;
    final accent = variant.color(variant.config.menu.accentIndex);
    canvas.drawCircle(
      center,
      size.shortestSide * .38,
      Paint()
        ..color = accent.withValues(alpha: .12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28),
    );

    switch (variant.config.menu.heroStyle) {
      case MenuHeroStyle.neonPortal:
        _paintPortal(canvas, center, phase, size.shortestSide);
      case MenuHeroStyle.orchardBasket:
        _paintBasket(canvas, center, phase);
      case MenuHeroStyle.blueprintPrism:
        _paintBlueprint(canvas, center, phase);
      case MenuHeroStyle.sugarWheel:
        _paintIdentityOrbit(canvas, center, phase, ringRadius: 56);
        canvas.drawCircle(
          center,
          28,
          Paint()..color = variant.color(0).withValues(alpha: .28),
        );
      case MenuHeroStyle.forestTotem:
        _paintForest(canvas, center, phase);
      case MenuHeroStyle.crystalCrown:
        _paintCrown(canvas, center, phase);
      case MenuHeroStyle.orbitalMission:
        _paintOrbit(canvas, center, phase);
    }
  }

  void _paintPortal(Canvas canvas, Offset center, double phase, double extent) {
    for (var ring = 0; ring < 3; ring++) {
      final radius = 34.0 + ring * 22;
      final paint =
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 7 - ring * 1.2
            ..strokeCap = StrokeCap.round;
      for (var segment = 0; segment < 4; segment++) {
        paint.color = variant.color(segment).withValues(alpha: .92 - ring * .2);
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          phase * (ring.isEven ? 1 : -1) + segment * pi / 2,
          pi * .34,
          false,
          paint,
        );
      }
    }
    canvas.drawCircle(
      center,
      min(22, extent * .13),
      Paint()..color = const Color(0xFFF7F7FF),
    );
  }

  void _paintBasket(Canvas canvas, Offset center, double phase) {
    final fruits = [
      Offset(-46, -20),
      Offset(-16, -32),
      Offset(17, -30),
      Offset(46, -17),
    ];
    for (var i = 0; i < fruits.length; i++) {
      IdentityPainter.paint(
        canvas,
        variant: variant,
        center: center + fruits[i] + Offset(0, sin(phase + i) * 3),
        radius: 19,
        identityIndex: i,
      );
    }
    final basket =
        Path()
          ..moveTo(center.dx - 68, center.dy - 6)
          ..quadraticBezierTo(
            center.dx - 55,
            center.dy + 58,
            center.dx,
            center.dy + 60,
          )
          ..quadraticBezierTo(
            center.dx + 55,
            center.dy + 58,
            center.dx + 68,
            center.dy - 6,
          )
          ..close();
    canvas.drawPath(
      basket,
      Paint()..color = variant.color(2).withValues(alpha: .3),
    );
    canvas.drawPath(
      basket,
      Paint()
        ..color = variant.color(2).withValues(alpha: .86)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  void _paintBlueprint(Canvas canvas, Offset center, double phase) {
    final line =
        Paint()
          ..color = variant.color(1).withValues(alpha: .55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(phase * .12);
    canvas.drawRect(const Rect.fromLTWH(-58, -58, 116, 116), line);
    canvas.drawCircle(Offset.zero, 46, line);
    canvas.restore();
    _paintIdentityOrbit(canvas, center, -phase * .2, ringRadius: 53);
  }

  void _paintIdentityOrbit(
    Canvas canvas,
    Offset center,
    double phase, {
    required double ringRadius,
  }) {
    for (var i = 0; i < 4; i++) {
      final angle = phase * .18 + i * pi / 2;
      IdentityPainter.paint(
        canvas,
        variant: variant,
        center: center + Offset.fromDirection(angle, ringRadius),
        radius: 16,
        identityIndex: i,
      );
    }
  }

  void _paintForest(Canvas canvas, Offset center, double phase) {
    final canopy = Paint()..color = variant.color(2).withValues(alpha: .12);
    for (var i = 0; i < 8; i++) {
      final angle = i * pi / 4 + phase * .025;
      canvas.drawOval(
        Rect.fromCenter(
          center: center + Offset.fromDirection(angle, 58),
          width: 36,
          height: 20,
        ),
        canopy,
      );
    }
    IdentityPainter.paint(
      canvas,
      variant: variant,
      center: center,
      radius: 47,
      identityIndex: 0,
    );
  }

  void _paintCrown(Canvas canvas, Offset center, double phase) {
    final positions = [
      Offset(-52, 9),
      Offset(-19, -30),
      Offset(19, -30),
      Offset(52, 9),
    ];
    for (var i = 0; i < positions.length; i++) {
      IdentityPainter.paint(
        canvas,
        variant: variant,
        center: center + positions[i] + Offset(0, sin(phase + i * .8) * 3),
        radius: i == 1 || i == 2 ? 24 : 20,
        identityIndex: i,
      );
    }
    final base = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center + const Offset(0, 42),
        width: 126,
        height: 18,
      ),
      const Radius.circular(7),
    );
    canvas.drawRRect(
      base,
      Paint()..color = variant.color(2).withValues(alpha: .82),
    );
  }

  void _paintOrbit(Canvas canvas, Offset center, double phase) {
    final orbit =
        Paint()
          ..color = variant.color(1).withValues(alpha: .55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-.22);
    canvas.drawOval(const Rect.fromLTWH(-78, -38, 156, 76), orbit);
    canvas.restore();
    IdentityPainter.paint(
      canvas,
      variant: variant,
      center: center,
      radius: 35,
      identityIndex: 0,
    );
    final craft = center + Offset.fromDirection(phase, 75);
    IdentityPainter.paint(
      canvas,
      variant: variant,
      center: craft,
      radius: 18,
      identityIndex: 1,
    );
  }

  @override
  bool shouldRepaint(_MenuHeroPainter oldDelegate) =>
      oldDelegate.variant != variant;
}
