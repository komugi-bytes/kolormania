import 'package:flutter/material.dart';

import '../../app/palette.dart';
import '../../app/typography.dart';
import 'animated_counter.dart';

/// The player's star balance, shown in the HUD, the menu and the shop header.
///
/// The star glyph carries the one gameplay color allowed in chrome (amber, the
/// same hue the collectible is drawn in) so the balance reads as currency at a
/// glance without a label.
class StarChip extends StatelessWidget {
  const StarChip({
    required this.count,
    this.compact = false,
    this.animate = true,
    super.key,
  });

  final int count;

  /// HUD sizing: tighter padding and smaller type.
  final bool compact;

  /// Tween to new balances. Off when the value jumps for a non-earn reason
  /// (opening the shop after a purchase, resetting progress).
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final fontSize = compact ? 14.0 : 18.0;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 14,
        vertical: compact ? 5 : 8,
      ),
      decoration: BoxDecoration(
        color: Palette.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Palette.textMuted.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: fontSize + 6, color: Palette.game[2]),
          SizedBox(width: compact ? 4 : 6),
          AnimatedCounter(
            value: count,
            duration:
                animate ? const Duration(milliseconds: 450) : Duration.zero,
            style: AppType.title.copyWith(fontSize: fontSize),
          ),
        ],
      ),
    );
  }
}
