import 'package:flutter/material.dart';

import '../../app/palette.dart';
import '../../app/game_variant.dart';
import '../../app/typography.dart';
import '../../data/progress_repository.dart';
import '../../game/color_switch_game.dart';
import '../../l10n/l10n.dart';
import '../../progression/progression_content.dart';
import '../responsive_layout.dart';
import '../widgets/widgets.dart';

class ModeSelectOverlay extends StatelessWidget {
  const ModeSelectOverlay({required this.game, super.key});

  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = AppResponsiveLayout.fromConstraints(constraints);
        return OverlayScrim(
          padding:
              layout.isCompact
                  ? const EdgeInsets.symmetric(horizontal: 20, vertical: 20)
                  : layout.pagePadding,
          child: OverlayPanel(
            key: const ValueKey('mode-select-panel'),
            maxWidth: layout.isCompact ? 420 : 860,
            padding: const EdgeInsets.all(18),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height - 112,
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Text(context.l10n.chooseMode, style: AppType.title),
                    const SizedBox(height: 18),
                    if (layout.isCompact)
                      for (final mode in GameMode.values) ...[
                        _ModeCard(game: game, mode: mode),
                        const SizedBox(height: 10),
                      ]
                    else
                      GridView.builder(
                        key: const ValueKey('mode-select-grid'),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: layout.isExpanded ? 3.1 : 2.65,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: GameMode.values.length,
                        itemBuilder:
                            (context, index) => _ModeCard(
                              game: game,
                              mode: GameMode.values[index],
                            ),
                      ),
                    if (!layout.isCompact) const SizedBox(height: 16),
                    PrimaryButton(
                      label: context.l10n.backToMenu,
                      compact: true,
                      onPressed: game.toMenu,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({required this.game, required this.mode});

  final ColorSwitchGame game;
  final GameMode mode;

  @override
  Widget build(BuildContext context) {
    final unlocked = game.isModeUnlocked(mode);
    final accent = game.variant.color(mode.index);
    final best = game.progress.progressSnapshot.bestScoreFor(mode);
    return PressScale(
      onPressed: unlocked ? () => game.startMode(mode) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: Palette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color:
                unlocked
                    ? accent.withValues(alpha: .45)
                    : Palette.textMuted.withValues(alpha: .15),
          ),
        ),
        child: Row(
          children: [
            Icon(_modeIcon(mode), color: unlocked ? accent : Palette.textMuted),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _modeDescription(context, mode),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.body.copyWith(
                      fontSize: 10,
                      color: Palette.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _modeName(context, mode),
                    style: AppType.title.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    unlocked
                        ? (best > 0
                            ? context.l10n.bestScore(best)
                            : context.l10n.tapPlayToBegin)
                        : context.l10n.unlockAtLevel(
                          ColorSwitchGame.modeUnlockLevel(mode),
                        ),
                    style: AppType.label.copyWith(
                      fontSize: 9,
                      color: Palette.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              unlocked ? Icons.play_arrow_rounded : Icons.lock_rounded,
              color: unlocked ? accent : Palette.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

String _modeName(BuildContext context, GameMode mode) => switch (mode) {
  GameMode.classic => context.l10n.classicMode,
  GameMode.sprint => context.l10n.sprintMode,
  GameMode.precision => context.l10n.precisionMode,
  GameMode.zen => context.l10n.zenMode,
  GameMode.oneLife => context.l10n.oneLifeMode,
};

String _modeDescription(BuildContext context, GameMode mode) => switch (mode) {
  GameMode.classic => context.l10n.classicModeDescription,
  GameMode.sprint => context.l10n.sprintModeDescription,
  GameMode.precision => context.l10n.precisionModeDescription,
  GameMode.zen => context.l10n.zenModeDescription,
  GameMode.oneLife => context.l10n.oneLifeModeDescription,
};

IconData _modeIcon(GameMode mode) => switch (mode) {
  GameMode.classic => Icons.all_inclusive_rounded,
  GameMode.sprint => Icons.timer_rounded,
  GameMode.precision => Icons.center_focus_strong_rounded,
  GameMode.zen => Icons.spa_rounded,
  GameMode.oneLife => Icons.favorite_border_rounded,
};
