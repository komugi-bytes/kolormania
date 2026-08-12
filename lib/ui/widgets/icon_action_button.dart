import 'package:flutter/widgets.dart';

import '../../app/palette.dart';
import 'press_scale.dart';

/// Circular glass button for pause, back and settings.
///
/// Deliberately low contrast: it sits over live gameplay in the HUD and must
/// never compete with the obstacles for attention.
class IconActionButton extends StatelessWidget {
  const IconActionButton({
    required this.icon,
    required this.onPressed,
    this.size = 44,
    this.semanticLabel,
    this.filled = true,
    super.key,
  });

  final IconData icon;

  /// Null renders the disabled state and swallows taps.
  final VoidCallback? onPressed;

  /// Diameter. Keep at or above 44 — it is a thumb target.
  final double size;

  final String? semanticLabel;

  /// Draw the translucent disc behind the glyph.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: PressScale(
        onPressed: onPressed,
        pressedScale: 0.88,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color:
                filled
                    ? Palette.surface.withValues(alpha: 0.85)
                    : const Color(0x00000000),
            border:
                filled
                    ? Border.all(
                      color: Palette.textMuted.withValues(alpha: 0.25),
                    )
                    : null,
          ),
          child: Icon(
            icon,
            size: size * 0.5,
            color: enabled ? Palette.text : Palette.textMuted,
          ),
        ),
      ),
    );
  }
}
