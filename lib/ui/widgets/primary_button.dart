import 'package:flutter/widgets.dart';

import '../../app/palette.dart';
import '../../app/typography.dart';
import 'press_scale.dart';

/// The one big affordance on a screen: PLAY, RETRY, BUY.
///
/// Filled with [Palette.text] by default because chrome stays monochrome — a
/// caller may pass a gameplay [color] when the button *is* about that color
/// (a skin purchase, for example), never for decoration.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.color,
    this.expand = true,
    this.compact = false,
    super.key,
  });

  final String label;

  /// Null renders the disabled state and swallows taps.
  final VoidCallback? onPressed;

  final IconData? icon;

  /// Fill color. Defaults to [Palette.text]; the foreground is always the
  /// background color so the label reads on any fill.
  final Color? color;

  /// Stretch to the parent's width. Off for side-by-side pairs.
  final bool expand;

  /// Smaller height/type, for secondary rows of actions.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final fill = color ?? Palette.text;
    final background = enabled ? fill : Palette.surface;
    final foreground = enabled ? Palette.bgBottom : Palette.textMuted;
    final height = compact ? 48.0 : 62.0;

    return PressScale(
      onPressed: onPressed,
      child: Container(
        height: height,
        width: expand ? double.infinity : null,
        padding: EdgeInsets.symmetric(horizontal: compact ? 22 : 32),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(height / 2),
          boxShadow:
              enabled
                  ? [
                    BoxShadow(
                      color: fill.withValues(alpha: 0.28),
                      blurRadius: 24,
                      spreadRadius: -4,
                      offset: const Offset(0, 8),
                    ),
                  ]
                  : null,
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: compact ? 20 : 24, color: foreground),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppType.title.copyWith(
                  color: foreground,
                  fontSize: compact ? 16 : 20,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
