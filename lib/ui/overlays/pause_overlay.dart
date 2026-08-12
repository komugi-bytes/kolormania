import 'package:flutter/material.dart';

import '../../game/color_switch_game.dart';
import '../../l10n/l10n.dart';
import '../responsive_layout.dart';
import '../widgets/widgets.dart';

/// Screen 5: a real stop, not a dimmed screen.
///
/// The game loop is genuinely halted behind this panel — `updateTree` returns
/// without touching a child — so the frozen world showing through the scrim is
/// the actual last frame, not a slowed one. The quick toggles are here because
/// the single most common reason to pause is "this is playing out loud and I am
/// on a bus", and making that a three-tap trip through Settings is the wrong
/// answer to it.
class PauseOverlay extends StatefulWidget {
  const PauseOverlay({required this.game, super.key});

  final ColorSwitchGame game;

  @override
  State<PauseOverlay> createState() => _PauseOverlayState();
}

class _PauseOverlayState extends State<PauseOverlay> {
  ColorSwitchGame get _game => widget.game;

  Future<void> _setMusic(bool value) async {
    await _game.settings.setMusic(value);
    _game.applyAudioSettings();
    if (mounted) setState(() {});
  }

  Future<void> _setSfx(bool value) async {
    await _game.settings.setSfx(value);
    _game.applyAudioSettings();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final layout = AppResponsiveLayout.fromConstraints(
      BoxConstraints.tight(MediaQuery.sizeOf(context)),
    );
    return OverlayScrim(
      // Tapping outside resumes: pause is the one overlay where the safest
      // possible mis-tap is "carry on", because the world is frozen anyway.
      onDismiss: _game.resume,
      padding:
          layout.isCompact
              ? const EdgeInsets.symmetric(horizontal: 24, vertical: 32)
              : layout.pagePadding,
      child: OverlayPanel(
        maxWidth: layout.isCompact ? 420 : 520,
        title: context.l10n.paused,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PrimaryButton(
              label: context.l10n.resume,
              icon: Icons.play_arrow_rounded,
              onPressed: _game.resume,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: context.l10n.restart,
                    compact: true,
                    onPressed: _game.startRun,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(
                    label: context.l10n.menu,
                    compact: true,
                    onPressed: _game.toMenu,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(height: 24),
            ToggleRow(
              label: context.l10n.music,
              icon: Icons.music_note_rounded,
              value: _game.settings.music,
              onChanged: _setMusic,
            ),
            ToggleRow(
              label: context.l10n.soundEffects,
              icon: Icons.graphic_eq_rounded,
              value: _game.settings.sfx,
              onChanged: _setSfx,
            ),
          ],
        ),
      ),
    );
  }
}
