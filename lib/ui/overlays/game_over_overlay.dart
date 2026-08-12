import 'package:flutter/material.dart';

import '../../app/palette.dart';
import '../../app/game_variant.dart';
import '../../app/typography.dart';
import '../../data/progress_repository.dart';
import '../../game/color_switch_game.dart';
import '../../l10n/l10n.dart';
import '../../progression/progression_content.dart';
import '../../progression/progression_catalog.dart';
import '../../progression/progression_engine.dart';
import '../responsive_layout.dart';
import '../widgets/widgets.dart';

/// Screen 6: the tally, and the one-tap way back into a run.
///
/// The design budget for death-to-playing is one second, so RETRY is the biggest
/// thing on the panel and there is no confirmation anywhere on this screen. The
/// count-up on the score is the only animation allowed to delay anything, and it
/// does not gate the buttons — a player who is already tapping RETRY never has
/// to watch it finish.
class GameOverOverlay extends StatefulWidget {
  const GameOverOverlay({required this.game, super.key});

  final ColorSwitchGame game;

  @override
  State<GameOverOverlay> createState() => _GameOverOverlayState();
}

class _GameOverOverlayState extends State<GameOverOverlay> {
  ColorSwitchGame get _game => widget.game;

  /// Guards the revive button while the (stubbed) rewarded ad is in flight, so
  /// a double tap cannot spend the one revive twice.
  bool _reviving = false;

  Future<void> _revive() async {
    setState(() => _reviving = true);
    final granted = await _game.revive();
    // On success the phase has already left `dead` and this overlay is being
    // torn down; only the failure path needs the button back.
    if (mounted && !granted) {
      setState(() => _reviving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _game.progress;
    final canRevive =
        _game.activeMode.value != GameMode.oneLife &&
        !_reviving &&
        !_game.reviveUsed.value &&
        _game.ads.isRewardedReady;

    final summary = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ValueListenableBuilder<bool>(
          valueListenable: _game.isNewBest,
          builder:
              (context, isNewBest, _) => _Tally(
                score: _game.score.value,
                best: progress.bestScore,
                isNewBest: isNewBest,
              ),
        ),
        const SizedBox(height: 16),
        _StarsEarned(count: _game.starsThisRun.value),
        ValueListenableBuilder<RunProgressResult?>(
          valueListenable: _game.lastRunProgress,
          builder:
              (context, result, _) =>
                  result == null
                      ? const SizedBox.shrink()
                      : Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Column(
                          children: [
                            Text(
                              context.l10n.runXpEarned(result.xpEarned),
                              style: AppType.label.copyWith(
                                color: _game.variant.color(1),
                              ),
                            ),
                            if (result.newCollectionItemIds.isNotEmpty ||
                                result.newJourneyRewardIds.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                context.l10n.newDiscovery,
                                style: AppType.label.copyWith(
                                  color: Palette.game[2],
                                ),
                              ),
                            ],
                            const SizedBox(height: 4),
                            Builder(
                              builder: (context) {
                                final level =
                                    progress.progressSnapshot.playerLevel;
                                final next =
                                    progressionContentFor(_game.variant)
                                        .milestones
                                        .where(
                                          (milestone) =>
                                              milestone.level > level,
                                        )
                                        .firstOrNull;
                                return next == null
                                    ? const SizedBox.shrink()
                                    : Text(
                                      context.l10n.nextReward(
                                        context.l10n.levelReward(next.level),
                                      ),
                                      textAlign: TextAlign.center,
                                      style: AppType.label.copyWith(
                                        fontSize: 9,
                                      ),
                                    );
                              },
                            ),
                          ],
                        ),
                      ),
        ),
        if (_game.variant.config.perfectComboEnabled) ...[
          const SizedBox(height: 16),
          _RunStats(game: _game),
        ],
        if (_game.variant.config.harvestBasketEnabled) ...[
          const SizedBox(height: 16),
          _HarvestStats(game: _game),
        ],
        if (_game.variant.config.precisionPassEnabled) ...[
          const SizedBox(height: 16),
          _PrecisionStats(game: _game),
        ],
        if (_game.variant.config.sugarRushEnabled) ...[
          const SizedBox(height: 16),
          _SugarRushStats(game: _game),
        ],
        if (_game.variant.config.packShieldEnabled) ...[
          const SizedBox(height: 16),
          _PackShieldStats(game: _game),
        ],
        if (_game.variant.config.crystalForgeEnabled) ...[
          const SizedBox(height: 16),
          _CrystalForgeStats(game: _game),
        ],
        if (_game.variant.config.orbitCadenceEnabled) ...[
          const SizedBox(height: 16),
          _OrbitCadenceStats(game: _game),
        ],
      ],
    );
    final actions = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (canRevive) ...[
          PrimaryButton(
            label: context.l10n.revive,
            icon: Icons.favorite_rounded,
            color: Palette.game[0],
            onPressed: _revive,
          ),
          const SizedBox(height: 12),
        ],
        PrimaryButton(
          label: context.l10n.retry,
          icon: Icons.refresh_rounded,
          onPressed: _game.retry,
        ),
        const SizedBox(height: 12),
        PrimaryButton(
          label: context.l10n.menu,
          compact: true,
          onPressed: _game.toMenu,
        ),
        const SizedBox(height: 8),
        PrimaryButton(
          label: context.l10n.viewProgress,
          compact: true,
          onPressed: _game.toProgression,
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = AppResponsiveLayout.fromConstraints(constraints);
        return OverlayScrim(
          padding:
              layout.isCompact
                  ? const EdgeInsets.symmetric(horizontal: 24, vertical: 32)
                  : layout.pagePadding,
          child: OverlayPanel(
            key: const ValueKey('game-over-panel'),
            maxWidth: layout.isCompact ? 420 : 780,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height - 112,
              ),
              child: SingleChildScrollView(
                child:
                    layout.isCompact
                        ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            summary,
                            const SizedBox(height: 24),
                            actions,
                          ],
                        )
                        : Row(
                          key: const ValueKey('game-over-wide-content'),
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(child: summary),
                            SizedBox(width: layout.columnGap),
                            Expanded(child: actions),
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

class _OrbitCadenceStats extends StatelessWidget {
  const _OrbitCadenceStats({required this.game});

  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (game.isDailyChallenge.value) ...[
          Text(
            context.l10n.dailyChallengeBadge,
            style: AppType.label.copyWith(color: Palette.game[1]),
          ),
          const SizedBox(height: 10),
        ],
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 18,
          runSpacing: 10,
          children: [
            _Stat(
              value: game.gravityAssists.value,
              label: context.l10n.gravityAssistsLabel,
            ),
            _Stat(
              value: game.orbitsCompleted.value,
              label: context.l10n.orbitsCompletedLabel,
            ),
            _Stat(
              value: game.orbitsCompleted.value * ColorSwitchGame.orbitBonus,
              label: context.l10n.orbitBonusLabel,
            ),
          ],
        ),
      ],
    );
  }
}

class _CrystalForgeStats extends StatelessWidget {
  const _CrystalForgeStats({required this.game});

  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (game.isDailyChallenge.value) ...[
          Text(
            context.l10n.dailyChallengeBadge,
            style: AppType.label.copyWith(color: Palette.game[1]),
          ),
          const SizedBox(height: 10),
        ],
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 18,
          runSpacing: 10,
          children: [
            _Stat(
              value: game.polishedGems.value,
              label: context.l10n.polishedGemsLabel,
            ),
            _Stat(
              value: game.crystalCrownsForged.value,
              label: context.l10n.crystalCrownsLabel,
            ),
            _Stat(
              value:
                  game.crystalCrownsForged.value *
                  ColorSwitchGame.crystalForgeBonus,
              label: context.l10n.crystalBonusLabel,
            ),
          ],
        ),
      ],
    );
  }
}

class _PackShieldStats extends StatelessWidget {
  const _PackShieldStats({required this.game});

  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (game.isDailyChallenge.value) ...[
          Text(
            context.l10n.dailyChallengeBadge,
            style: AppType.label.copyWith(color: Palette.game[1]),
          ),
          const SizedBox(height: 10),
        ],
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 18,
          runSpacing: 10,
          children: [
            _Stat(
              value: game.packShieldsEarned.value,
              label: context.l10n.shieldsEarnedLabel,
            ),
            _Stat(
              value: game.packRescues.value,
              label: context.l10n.packRescuesLabel,
            ),
            _Stat(
              value: game.packRescues.value * ColorSwitchGame.packRescueBonus,
              label: context.l10n.rescueBonusLabel,
            ),
          ],
        ),
      ],
    );
  }
}

class _SugarRushStats extends StatelessWidget {
  const _SugarRushStats({required this.game});

  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (game.isDailyChallenge.value) ...[
          Text(
            context.l10n.dailyChallengeBadge,
            style: AppType.label.copyWith(color: Palette.game[1]),
          ),
          const SizedBox(height: 10),
        ],
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 18,
          runSpacing: 10,
          children: [
            _Stat(
              value: game.sugarRushActivations.value,
              label: context.l10n.sugarRushesLabel,
            ),
            _Stat(
              value: game.sugarRushClears.value,
              label: context.l10n.rushClearsLabel,
            ),
            _Stat(
              value: game.sugarRushClears.value,
              label: context.l10n.sugarBonusLabel,
            ),
          ],
        ),
      ],
    );
  }
}

class _PrecisionStats extends StatelessWidget {
  const _PrecisionStats({required this.game});

  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (game.isDailyChallenge.value) ...[
          Text(
            context.l10n.dailyChallengeBadge,
            style: AppType.label.copyWith(color: Palette.game[1]),
          ),
          const SizedBox(height: 10),
        ],
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 18,
          runSpacing: 10,
          children: [
            _Stat(
              value: game.precisionPasses.value,
              label: context.l10n.precisionPassesLabel,
            ),
            _Stat(
              value: game.blueprintsCompleted.value,
              label: context.l10n.blueprintsLabel,
            ),
            _Stat(
              value: game.maxPrecisionChain.value,
              label: context.l10n.bestPrecisionChainLabel,
            ),
          ],
        ),
      ],
    );
  }
}

class _HarvestStats extends StatelessWidget {
  const _HarvestStats({required this.game});

  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (game.isDailyChallenge.value) ...[
          Text(
            context.l10n.dailyChallengeBadge,
            style: AppType.label.copyWith(color: Palette.game[1]),
          ),
          const SizedBox(height: 10),
        ],
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 18,
          runSpacing: 10,
          children: [
            _Stat(
              value: game.fruitsCollected.value,
              label: context.l10n.fruitsCollectedLabel,
            ),
            _Stat(
              value: game.basketsCompleted.value,
              label: context.l10n.basketsFilledLabel,
            ),
            _Stat(
              value:
                  game.basketsCompleted.value *
                  ColorSwitchGame.harvestBasketBonus,
              label: context.l10n.harvestBonusLabel,
            ),
          ],
        ),
      ],
    );
  }
}

class _RunStats extends StatelessWidget {
  const _RunStats({required this.game});

  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (game.isDailyChallenge.value) ...[
          Text(
            context.l10n.dailyChallengeBadge,
            style: AppType.label.copyWith(color: Palette.game[1]),
          ),
          const SizedBox(height: 10),
        ],
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 18,
          runSpacing: 10,
          children: [
            _Stat(
              value: game.obstaclesCleared.value,
              label: context.l10n.obstaclesClearedLabel,
            ),
            _Stat(
              value: game.perfectPasses.value,
              label: context.l10n.perfectPassesLabel,
            ),
            _Stat(
              value: game.maxCombo.value,
              label: context.l10n.maxComboLabel,
            ),
          ],
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$value', style: AppType.title.copyWith(fontSize: 20)),
        Text(label, style: AppType.label.copyWith(fontSize: 10)),
      ],
    );
  }
}

class _Tally extends StatelessWidget {
  const _Tally({
    required this.score,
    required this.best,
    required this.isNewBest,
  });

  final int score;
  final int best;
  final bool isNewBest;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          isNewBest ? context.l10n.newBest : context.l10n.score,
          style: AppType.label,
        ),
        const SizedBox(height: 6),
        AnimatedCounter(
          value: score,
          duration: const Duration(milliseconds: 700),
          textAlign: TextAlign.center,
          style: AppType.display.copyWith(
            color: isNewBest ? Palette.game[2] : Palette.text,
          ),
        ),
        const SizedBox(height: 6),
        // Suppressed on a new best: "BEST 12" directly under a 12 the player
        // just set is noise, and the NEW BEST label already said it.
        if (!isNewBest)
          Text(context.l10n.bestScore(best), style: AppType.label),
      ],
    );
  }
}

class _StarsEarned extends StatelessWidget {
  const _StarsEarned({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) {
      return const SizedBox.shrink();
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.star_rounded, size: 20, color: Palette.game[2]),
        const SizedBox(width: 6),
        Text(
          context.l10n.starsThisRun(count),
          style: AppType.body.copyWith(color: Palette.textMuted),
        ),
      ],
    );
  }
}
