import 'package:flutter/material.dart';

import '../../app/palette.dart';
import '../../app/game_variant.dart';
import '../../app/typography.dart';
import '../../game/color_switch_game.dart';
import '../../l10n/l10n.dart';
import '../responsive_layout.dart';
import '../widgets/widgets.dart';

/// Screen 8: toggles, the tutorial, and the one destructive action in the app.
///
/// Reset progress is the only thing here that asks twice, and it deliberately
/// says what it will destroy rather than "are you sure". It also leaves settings
/// alone — a player wiping their score is not asking to have their audio
/// preferences reset, and `ProgressRepository.resetAll` is scoped to match.
class SettingsOverlay extends StatefulWidget {
  const SettingsOverlay({required this.game, super.key});

  final ColorSwitchGame game;

  @override
  State<SettingsOverlay> createState() => _SettingsOverlayState();
}

class _SettingsOverlayState extends State<SettingsOverlay> {
  ColorSwitchGame get _game => widget.game;

  bool _confirmingReset = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _askToReset() {
    setState(() => _confirmingReset = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _apply(Future<void> Function() write) async {
    await write();
    _game.applyAudioSettings();
    if (mounted) setState(() {});
  }

  Future<void> _reset() async {
    await _game.progress.resetAll();
    // The equipped skin has just been reset to the default; the world may still
    // be holding the old one if a board exists behind this screen.
    _game.world.applyEquippedSkin();
    if (mounted) {
      setState(() => _confirmingReset = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = _game.settings;
    final toggles = Column(
      children: [
        ToggleRow(
          label: context.l10n.music,
          icon: Icons.music_note_rounded,
          value: settings.music,
          onChanged: (v) => _apply(() => settings.setMusic(v)),
        ),
        ToggleRow(
          label: context.l10n.soundEffects,
          icon: Icons.graphic_eq_rounded,
          value: settings.sfx,
          onChanged: (v) => _apply(() => settings.setSfx(v)),
        ),
        ToggleRow(
          label: context.l10n.haptics,
          icon: Icons.vibration_rounded,
          subtitle: context.l10n.hapticsDescription,
          value: settings.haptics,
          onChanged: (v) => _apply(() => settings.setHaptics(v)),
        ),
        if (_game.variant == GameVariant.colorFun)
          ToggleRow(
            label: context.l10n.colorSymbols,
            icon: Icons.category_rounded,
            subtitle: context.l10n.colorSymbolsDescription,
            value: settings.colorSymbols,
            onChanged: (v) => _apply(() => settings.setColorSymbols(v)),
          ),
      ],
    );
    final actions = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrimaryButton(
          label: context.l10n.howToPlay,
          compact: true,
          onPressed: _game.toHowTo,
        ),
        const SizedBox(height: 12),
        _ResetProgress(
          confirming: _confirmingReset,
          onAsk: _askToReset,
          onCancel: () => setState(() => _confirmingReset = false),
          onConfirm: _reset,
        ),
        const SizedBox(height: 20),
        Text(
          switch (_game.variant) {
            GameVariant.colorFun => context.l10n.credits,
            GameVariant.fruitFun => context.l10n.fruitCredits,
            GameVariant.shapeFun => context.l10n.shapeCredits,
            GameVariant.candyFun => context.l10n.candyCredits,
            GameVariant.animalFun => context.l10n.animalCredits,
            GameVariant.gemFun => context.l10n.gemCredits,
            GameVariant.spaceFun => context.l10n.spaceCredits,
          },
          textAlign: TextAlign.center,
          style: AppType.label.copyWith(fontSize: 10),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = AppResponsiveLayout.fromConstraints(constraints);
        return OverlayScrim(
          alignment: Alignment.topCenter,
          padding:
              layout.isCompact
                  ? const EdgeInsets.symmetric(horizontal: 24, vertical: 32)
                  : layout.pagePadding,
          child: SingleChildScrollView(
            controller: _scrollController,
            child: OverlayPanel(
              key: const ValueKey('settings-panel'),
              maxWidth: layout.isCompact ? 420 : 820,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconActionButton(
                        icon: Icons.arrow_back_rounded,
                        semanticLabel: context.l10n.backToMenu,
                        onPressed: _game.toMenu,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          context.l10n.settings,
                          style: AppType.title,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (layout.isCompact) ...[
                    toggles,
                    const Divider(height: 28),
                    actions,
                  ] else
                    Row(
                      key: const ValueKey('settings-wide-content'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: toggles),
                        SizedBox(width: layout.columnGap),
                        Expanded(child: actions),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ResetProgress extends StatelessWidget {
  const _ResetProgress({
    required this.confirming,
    required this.onAsk,
    required this.onCancel,
    required this.onConfirm,
  });

  final bool confirming;
  final VoidCallback onAsk;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    if (!confirming) {
      return PressScale(
        onPressed: onAsk,
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Palette.textMuted.withValues(alpha: 0.3)),
          ),
          child: Text(context.l10n.resetProgress, style: AppType.label),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.resetWarning,
          textAlign: TextAlign.center,
          style: AppType.body.copyWith(color: Palette.textMuted, fontSize: 14),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: PrimaryButton(
                label: context.l10n.cancel,
                compact: true,
                onPressed: onCancel,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PrimaryButton(
                label: context.l10n.erase,
                compact: true,
                color: Palette.game[0],
                onPressed: onConfirm,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
