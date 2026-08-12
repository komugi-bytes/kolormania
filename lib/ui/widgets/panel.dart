import 'package:flutter/widgets.dart';

import '../../app/palette.dart';
import '../../app/typography.dart';

/// Full-bleed dim layer that every modal overlay (pause, game over, shop,
/// settings) sits on.
///
/// It is deliberately translucent: the game keeps rendering underneath, and
/// seeing the frozen world behind the panel is what makes a pause read as a
/// pause rather than a route change.
class OverlayScrim extends StatelessWidget {
  const OverlayScrim({
    required this.child,
    this.onDismiss,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
    this.alignment = Alignment.center,
    super.key,
  });

  final Widget child;

  /// Tapping the scrim outside the child. Null makes the overlay modal.
  final VoidCallback? onDismiss;

  final EdgeInsets padding;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onDismiss,
      child: ColoredBox(
        color: Palette.overlayScrim,
        child: SafeArea(
          child: Padding(
            padding: padding,
            child: Align(
              alignment: alignment,
              // Absorbs the scrim's dismiss tap so a tap on the panel body
              // does not close the overlay.
              child: GestureDetector(onTap: () {}, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// The card treatment shared by every overlay: rounded surface, hairline
/// border, one soft shadow. Keeping it in one place is what stops the seven
/// screens from drifting apart.
class OverlayPanel extends StatelessWidget {
  const OverlayPanel({
    required this.child,
    this.title,
    this.padding = const EdgeInsets.all(24),
    this.maxWidth = 420,
    super.key,
  });

  final Widget child;

  /// Rendered as the panel heading above [child] when given.
  final String? title;

  final EdgeInsets padding;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Palette.surface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Palette.textMuted.withValues(alpha: 0.16)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 32,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null) ...[
                Text(title!, textAlign: TextAlign.center, style: AppType.title),
                const SizedBox(height: 20),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }
}
