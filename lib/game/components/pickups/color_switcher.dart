import 'dart:ui';

import '../../../app/palette.dart';
import '../../../app/game_variant.dart';
import '../../identity/identity_painter.dart';
import '../../../logic/constants.dart';
import 'pickup.dart';

/// The disc that changes the ball's colour.
///
/// It is drawn as a slowly turning sweep of all four gameplay colours, which is
/// the whole tutorial for this object: it is the only thing on screen wearing
/// every colour at once, so "this changes what colour I am" is legible without a
/// word of text. The planner guarantees it sits at least `switcherLeadDistance`
/// before the obstacle it guards, so the player always has a full jump arc to
/// read the new colour (§7).
class ColorSwitcher extends PickupComponent {
  ColorSwitcher({required super.position, this.variant = GameVariant.colorFun})
    : super(radius: colorSwitcherRadius);

  final GameVariant variant;
  bool showColorSymbols = false;

  /// Turns slowly — fast enough to read as alive, slow enough that it never
  /// competes with a rotating obstacle for the eye.
  static const double _spinRate = 0.9;

  @override
  PickupKind get kind => PickupKind.colorSwitcher;

  final Paint _sweepPaint = Paint()..isAntiAlias = true;
  final Paint _holePaint =
      Paint()
        ..isAntiAlias = true
        ..color = Palette.bgBottom;

  /// Built once and spun by rotating the canvas instead. Rebuilding a sweep
  /// gradient every frame is the expensive way to draw a 30px disc, and there
  /// is one of these per obstacle on screen.
  Shader? _shader;

  @override
  void render(Canvas canvas) {
    _shader ??= Gradient.sweep(
      Offset.zero,
      // The palette plus a closing repeat of its first colour, so violet meets
      // rose in a blend rather than a hard seam.
      [...variant.gameColors, variant.gameColors.first],
      const [0.0, 0.25, 0.5, 0.75, 1.0],
    );
    _sweepPaint.shader = _shader;

    canvas.save();
    canvas.rotate(elapsed * _spinRate);
    canvas.drawCircle(Offset.zero, radius, _sweepPaint);
    canvas.restore();

    // A hole rather than a solid disc: at this size four hues blur into a muddy
    // wheel, while a ring keeps each of them readable.
    canvas.drawCircle(Offset.zero, radius * 0.42, _holePaint);

    if (variant.config.paintsIdentityGlyph || showColorSymbols) {
      for (var i = 0; i < variant.gameColors.length; i++) {
        final angle = elapsed * _spinRate + i * 1.5707963267948966;
        IdentityPainter.paint(
          canvas,
          variant: variant,
          center: Offset.fromDirection(angle, radius * 0.69),
          radius: radius * 0.26,
          identityIndex: i,
        );
      }
    }
  }
}
