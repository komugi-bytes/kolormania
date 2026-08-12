import 'package:flutter/widgets.dart';

import '../../app/palette.dart';
import '../../data/skins.dart';

/// Static, canvas-drawn preview of a [Skin].
///
/// The shop shows ~10 of these at once, so it is deliberately animation-free
/// and shader-free: every style is plain fills and arcs plus one radial
/// gradient, no `MaskFilter.blur` and no `saveLayer`. Everything scales off the
/// shorter side, so the same widget reads correctly in a 40px grid cell and in
/// a 200px hero slot.
///
/// Pass [size] for an explicit square, otherwise give it bounded constraints
/// and it fills them.
class SkinPreview extends StatelessWidget {
  const SkinPreview({
    required this.skin,
    this.colorIndex = 1,
    this.size,
    this.locked = false,
    super.key,
  });

  final Skin skin;

  /// Which gameplay color to draw the ball in. The shop keeps this fixed per
  /// tile so the grid does not turn into a rainbow.
  final int colorIndex;

  final double? size;

  /// Not owned yet: drawn in chrome grey so the color reads as "unavailable".
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: size == null ? Size.infinite : Size.square(size!),
      painter: _SkinPainter(skin: skin, colorIndex: colorIndex, locked: locked),
    );
  }
}

class _SkinPainter extends CustomPainter {
  const _SkinPainter({
    required this.skin,
    required this.colorIndex,
    required this.locked,
  });

  final Skin skin;
  final int colorIndex;
  final bool locked;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final side = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);
    final ball = side * 0.17;
    final color =
        locked
            ? Palette.textMuted
            : Palette.game[colorIndex % Palette.game.length];
    final intensity = skin.intensity.clamp(0.2, 2.0);

    switch (skin.style) {
      case SkinStyle.plain:
        break;
      case SkinStyle.glow:
        final halo = ball * 2.6 * intensity;
        canvas.drawCircle(
          center,
          halo,
          Paint()
            ..shader = RadialGradient(
              colors: [
                color.withValues(alpha: 0.55),
                color.withValues(alpha: 0.0),
              ],
              stops: const [0.25, 1.0],
            ).createShader(Rect.fromCircle(center: center, radius: halo)),
        );
      case SkinStyle.trail:
        // The ball only ever moves vertically, so the trail hangs below it.
        const dots = 4;
        for (var i = dots; i >= 1; i--) {
          final t = i / (dots + 1);
          canvas.drawCircle(
            center.translate(0, ball * 1.5 * i * intensity),
            ball * (1 - t * 0.7),
            Paint()..color = color.withValues(alpha: 0.45 * (1 - t)),
          );
        }
      case SkinStyle.orbit:
        final r = ball * 2.0;
        final stroke = (side * 0.045).clamp(1.0, 8.0);
        final rect = Rect.fromCircle(center: center, radius: r);
        final other =
            locked
                ? Palette.textMuted.withValues(alpha: 0.45)
                : Palette.game[(colorIndex + 1) % Palette.game.length];
        final arc =
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = stroke
              ..strokeCap = StrokeCap.round;
        // Fixed phase: a preview that spins would cost a repaint per frame per
        // tile in the shop grid.
        canvas.drawArc(rect, -2.6, 2.2, false, arc..color = color);
        canvas.drawArc(rect, 0.55, 2.2, false, arc..color = other);
    }

    canvas.drawCircle(center, ball, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SkinPainter old) =>
      old.skin.id != skin.id ||
      old.skin.style != skin.style ||
      old.skin.intensity != skin.intensity ||
      old.colorIndex != colorIndex ||
      old.locked != locked;
}
