import 'package:flutter/material.dart';

import '../../app/palette.dart';
import '../../app/typography.dart';

/// Label + switch, used by settings and the quick toggles on the pause screen.
///
/// The whole row is the hit target, not just the switch: on a phone held in one
/// hand the switch alone is a 40px target at the far edge of the panel.
class ToggleRow extends StatelessWidget {
  const ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.icon,
    this.subtitle,
    super.key,
  });

  final String label;
  final bool value;

  /// Null disables the row.
  final ValueChanged<bool>? onChanged;

  final IconData? icon;

  /// Optional one-line explanation under the label.
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final labelColor = enabled ? Palette.text : Palette.textMuted;

    return Semantics(
      toggled: value,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged!(!value) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: labelColor),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppType.body.copyWith(color: labelColor),
                    ),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(subtitle!, style: AppType.label),
                      ),
                  ],
                ),
              ),
              // Excluded from semantics so the row reports one toggle, not two.
              ExcludeSemantics(
                child: Switch(value: value, onChanged: onChanged),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
