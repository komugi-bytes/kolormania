import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/palette.dart';
import '../../app/game_variant.dart';
import '../../data/progress_repository.dart';
import '../../app/typography.dart';
import '../../game/color_switch_game.dart';
import '../../game/game_phase.dart';
import '../../game/identity/fruit_painter.dart';
import '../../game/identity/shape_painter.dart';
import '../../game/identity/candy_painter.dart';
import '../../game/identity/gem_painter.dart';
import '../../l10n/l10n.dart';
import '../../progression/progression_content.dart';
import '../responsive_layout.dart';
import '../widgets/widgets.dart';

/// Screen 4: the only chrome that sits over live gameplay.
///
/// Everything here is deliberately quiet. The score is large but at low opacity,
/// the star count is a small chip and the pause button is the low-contrast glass
/// treatment — the obstacles are what the player must read, and any HUD element
/// bright enough to compete with them is a bug.
///
/// It stays mounted under the pause and game over panels so the score does not
/// pop out from beneath them.
class HudOverlay extends StatelessWidget {
  const HudOverlay({required this.game, super.key});

  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = AppResponsiveLayout.fromConstraints(constraints);
        final arenaSize = _gameplayArenaSize(layout.size);
        return Stack(
          fit: StackFit.expand,
          children: [
            if (layout.isExpanded)
              IgnorePointer(
                child: _DesktopGameContext(
                  game: game,
                  arenaWidth: arenaSize.width,
                ),
              ),
            Center(
              child: SizedBox.fromSize(
                key: const ValueKey('gameplay-hud-arena'),
                size: arenaSize,
                child: _buildArena(context),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildArena(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Stack(
          children: [
            // Everything that is a *readout* rather than a control is behind an
            // IgnorePointer. Without it the HUD silently eats jumps: a `Text`
            // hit-tests as opaque (RenderParagraph does, so that spans can carry
            // gesture recognizers), so tapping the score — a 64pt number in the
            // middle of the top of the screen — would do nothing at all.
            IgnorePointer(
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: _Score(score: game.score),
                  ),
                  if (game.activeMode.value == GameMode.sprint)
                    Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 62),
                        child: ValueListenableBuilder<double>(
                          valueListenable: game.sprintSecondsRemaining,
                          builder:
                              (context, seconds, _) => Text(
                                '${seconds.ceil()}s',
                                style: AppType.title.copyWith(
                                  fontSize: 16,
                                  color:
                                      seconds <= 10
                                          ? Palette.game[0]
                                          : Palette.textMuted,
                                ),
                              ),
                        ),
                      ),
                    ),
                  if (game.progress.progressSnapshot.bestScoreFor(
                        game.activeMode.value,
                      ) >
                      0)
                    Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 54),
                        child: _GhostPace(
                          score: game.score,
                          target: game.progress.progressSnapshot.bestScoreFor(
                            game.activeMode.value,
                          ),
                        ),
                      ),
                    ),
                  if (game.variant.config.perfectComboEnabled)
                    Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 72),
                        child: _ComboReadout(game: game),
                      ),
                    ),
                  if (game.variant.config.precisionPassEnabled)
                    Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 72),
                        child: _PrecisionReadout(game: game),
                      ),
                    ),
                  Align(
                    alignment: Alignment.topLeft,
                    child: ValueListenableBuilder<int>(
                      valueListenable: game.starsThisRun,
                      builder:
                          (context, stars, _) =>
                              StarChip(count: stars, compact: true),
                    ),
                  ),
                  if (game.variant.config.harvestBasketEnabled)
                    Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 42),
                        child: _HarvestReadout(game: game),
                      ),
                    ),
                  if (game.variant.config.sugarRushEnabled)
                    Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 42),
                        child: _SugarRushReadout(game: game),
                      ),
                    ),
                  if (game.variant.config.packShieldEnabled)
                    Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 42),
                        child: _PackShieldReadout(game: game),
                      ),
                    ),
                  if (game.variant.config.crystalForgeEnabled)
                    Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 42),
                        child: _CrystalForgeReadout(game: game),
                      ),
                    ),
                  if (game.variant.config.orbitCadenceEnabled)
                    Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 42),
                        child: _OrbitCadenceReadout(game: game),
                      ),
                    ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: ValueListenableBuilder<GamePhase>(
                      valueListenable: game.phaseNotifier,
                      builder:
                          (context, phase, _) => AnimatedOpacity(
                            opacity: phase == GamePhase.ready ? 1 : 0,
                            duration: const Duration(milliseconds: 180),
                            child: const _TapToStart(),
                          ),
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.topRight,
              child: ValueListenableBuilder<GamePhase>(
                valueListenable: game.phaseNotifier,
                builder:
                    (context, phase, _) => IconActionButton(
                      icon: Icons.pause_rounded,
                      semanticLabel: context.l10n.pause,
                      // Disabled rather than hidden outside play: a control that
                      // vanishes under the thumb is worse than one that greys out.
                      onPressed: phase == GamePhase.playing ? game.pause : null,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Size _gameplayArenaSize(Size available) {
  const aspectRatio = .5;
  const maxWidth = 480.0;
  final width = min(
    min(available.width, maxWidth),
    available.height * aspectRatio,
  );
  return Size(width, width / aspectRatio);
}

class _DesktopGameContext extends StatelessWidget {
  const _DesktopGameContext({required this.game, required this.arenaWidth});

  final ColorSwitchGame game;
  final double arenaWidth;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      key: const ValueKey('gameplay-desktop-context'),
      minimum: const EdgeInsets.all(28),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: _ContextCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.variant.displayName.toUpperCase(),
                      style: AppType.title.copyWith(
                        color: game.variant.color(
                          game.variant.config.menu.accentIndex,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _localizedMode(context, game.activeMode.value),
                      style: AppType.body,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.l10n.levelLabel(
                        game.progress.progressSnapshot.playerLevel,
                      ),
                      style: AppType.label,
                    ),
                    if (game.isDailyChallenge.value) ...[
                      const SizedBox(height: 12),
                      Text(
                        context.l10n.dailyChallengeBadge,
                        style: AppType.label.copyWith(
                          color: game.variant.color(2),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: arenaWidth + 48),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _ContextCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.bestScore(
                        game.progress.progressSnapshot.bestScoreFor(
                          game.activeMode.value,
                        ),
                      ),
                      style: AppType.title,
                    ),
                    const SizedBox(height: 14),
                    const _KeyHint(
                      icon: Icons.keyboard_arrow_up,
                      keys: '␣  ·  W  ·  ↑',
                    ),
                    const SizedBox(height: 8),
                    const _KeyHint(icon: Icons.pause_rounded, keys: 'Esc'),
                    const SizedBox(height: 8),
                    const _KeyHint(
                      icon: Icons.keyboard_return_rounded,
                      keys: '↵',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContextCard extends StatelessWidget {
  const _ContextCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 230),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Palette.surface.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Palette.text.withValues(alpha: .08)),
      ),
      child: Padding(padding: const EdgeInsets.all(20), child: child),
    ),
  );
}

class _KeyHint extends StatelessWidget {
  const _KeyHint({required this.icon, required this.keys});

  final IconData icon;
  final String keys;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 18, color: Palette.textMuted),
      const SizedBox(width: 10),
      Flexible(
        child: Text(
          keys,
          maxLines: 1,
          overflow: TextOverflow.fade,
          softWrap: false,
          style: AppType.label.copyWith(
            color: Palette.text,
            fontSize: 10,
            letterSpacing: .8,
          ),
        ),
      ),
    ],
  );
}

String _localizedMode(BuildContext context, GameMode mode) => switch (mode) {
  GameMode.classic => context.l10n.classicMode,
  GameMode.sprint => context.l10n.sprintMode,
  GameMode.precision => context.l10n.precisionMode,
  GameMode.zen => context.l10n.zenMode,
  GameMode.oneLife => context.l10n.oneLifeMode,
};

class _OrbitCadenceReadout extends StatelessWidget {
  const _OrbitCadenceReadout({required this.game});

  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        game.orbitCadence,
        game.orbitsCompleted,
        game.isDailyChallenge,
      ]),
      builder:
          (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (
                    var index = 0;
                    index < ColorSwitchGame.orbitCadenceSize;
                    index++
                  ) ...[
                    Icon(
                      Icons.public_rounded,
                      size: 19,
                      color:
                          index < game.orbitCadence.value
                              ? game.variant.color(index + 1)
                              : Palette.textMuted.withValues(alpha: .2),
                    ),
                    if (index < ColorSwitchGame.orbitCadenceSize - 1)
                      const SizedBox(width: 4),
                  ],
                ],
              ),
              const SizedBox(height: 3),
              Text(
                context.l10n.orbitCadenceProgress(
                  game.orbitCadence.value,
                  ColorSwitchGame.orbitCadenceSize,
                ),
                style: AppType.label.copyWith(
                  color: Palette.textMuted.withValues(alpha: .78),
                  fontSize: 10,
                ),
              ),
              if (game.isDailyChallenge.value)
                Text(
                  context.l10n.dailyOrbitGoal(
                    game.orbitsCompleted.value,
                    game.activeDailyChallenge!.targetOrbits,
                  ),
                  style: AppType.label.copyWith(
                    color: Palette.textMuted.withValues(alpha: .7),
                    fontSize: 9,
                  ),
                ),
            ],
          ),
    );
  }
}

class _CrystalForgeReadout extends StatelessWidget {
  const _CrystalForgeReadout({required this.game});

  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        game.crystalChain,
        game.crystalCrownsForged,
        game.isDailyChallenge,
      ]),
      builder:
          (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (
                    var index = 0;
                    index < ColorSwitchGame.crystalForgeSize;
                    index++
                  ) ...[
                    Opacity(
                      opacity: index < game.crystalChain.value ? 1 : .2,
                      child: CustomPaint(
                        size: const Size.square(19),
                        painter: _GemIconPainter(index),
                      ),
                    ),
                    if (index < ColorSwitchGame.crystalForgeSize - 1)
                      const SizedBox(width: 3),
                  ],
                ],
              ),
              const SizedBox(height: 3),
              Text(
                context.l10n.crystalForgeProgress(
                  game.crystalChain.value,
                  ColorSwitchGame.crystalForgeSize,
                ),
                style: AppType.label.copyWith(
                  color: Palette.textMuted.withValues(alpha: .78),
                  fontSize: 10,
                ),
              ),
              if (game.isDailyChallenge.value)
                Text(
                  context.l10n.dailyCrystalGoal(
                    game.crystalCrownsForged.value,
                    game.activeDailyChallenge!.targetCrowns,
                  ),
                  style: AppType.label.copyWith(
                    color: Palette.textMuted.withValues(alpha: .7),
                    fontSize: 9,
                  ),
                ),
            ],
          ),
    );
  }
}

class _GemIconPainter extends CustomPainter {
  const _GemIconPainter(this.index);

  final int index;

  @override
  void paint(Canvas canvas, Size size) => GemPainter.paint(
    canvas,
    center: size.center(Offset.zero),
    radius: size.shortestSide * .42,
    identityIndex: index,
  );

  @override
  bool shouldRepaint(_GemIconPainter oldDelegate) => oldDelegate.index != index;
}

class _PackShieldReadout extends StatelessWidget {
  const _PackShieldReadout({required this.game});

  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        game.packShieldCharge,
        game.packShieldActive,
        game.packShieldsEarned,
        game.isDailyChallenge,
      ]),
      builder: (context, _) {
        final active = game.packShieldActive.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (
                  var index = 0;
                  index < ColorSwitchGame.packShieldChargeSize;
                  index++
                ) ...[
                  Icon(
                    Icons.pets_rounded,
                    size: 18,
                    color: variantColor(
                      game,
                      active || index < game.packShieldCharge.value,
                    ),
                  ),
                  if (index < ColorSwitchGame.packShieldChargeSize - 1)
                    const SizedBox(width: 4),
                ],
              ],
            ),
            const SizedBox(height: 3),
            Text(
              active
                  ? context.l10n.packShieldReady
                  : context.l10n.packShieldCharge(
                    game.packShieldCharge.value,
                    ColorSwitchGame.packShieldChargeSize,
                  ),
              style: AppType.label.copyWith(
                color:
                    active
                        ? game.variant.color(1)
                        : Palette.textMuted.withValues(alpha: .78),
                fontSize: 10,
              ),
            ),
            if (game.isDailyChallenge.value)
              Text(
                context.l10n.dailyShieldGoal(
                  game.packShieldsEarned.value,
                  game.activeDailyChallenge!.targetShields,
                ),
                style: AppType.label.copyWith(
                  color: Palette.textMuted.withValues(alpha: .7),
                  fontSize: 9,
                ),
              ),
          ],
        );
      },
    );
  }

  Color variantColor(ColorSwitchGame game, bool filled) =>
      filled ? game.variant.color(1) : Palette.textMuted.withValues(alpha: .2);
}

class _SugarRushReadout extends StatelessWidget {
  const _SugarRushReadout({required this.game});

  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        game.sugarCharge,
        game.sugarRushRemaining,
        game.sugarRushClears,
        game.isDailyChallenge,
      ]),
      builder: (context, _) {
        final active = game.sugarRushRemaining.value > 0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (
                  var index = 0;
                  index < ColorSwitchGame.sugarRushChargeSize;
                  index++
                ) ...[
                  Opacity(
                    opacity: active || index < game.sugarCharge.value ? 1 : .2,
                    child: CustomPaint(
                      size: const Size.square(21),
                      painter: _CandyIconPainter(index),
                    ),
                  ),
                  if (index < ColorSwitchGame.sugarRushChargeSize - 1)
                    const SizedBox(width: 3),
                ],
              ],
            ),
            const SizedBox(height: 4),
            Text(
              active
                  ? context.l10n.sugarRushActive(game.sugarRushRemaining.value)
                  : context.l10n.sugarCharge(
                    game.sugarCharge.value,
                    ColorSwitchGame.sugarRushChargeSize,
                  ),
              style: AppType.label.copyWith(
                color:
                    active
                        ? Palette.game[0]
                        : Palette.textMuted.withValues(alpha: .78),
                fontSize: 10,
              ),
            ),
            if (game.isDailyChallenge.value)
              Text(
                context.l10n.dailySugarGoal(
                  game.sugarRushClears.value,
                  game.activeDailyChallenge!.targetRushClears,
                ),
                style: AppType.label.copyWith(
                  color: Palette.textMuted.withValues(alpha: .7),
                  fontSize: 9,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CandyIconPainter extends CustomPainter {
  const _CandyIconPainter(this.identityIndex);

  final int identityIndex;

  @override
  void paint(Canvas canvas, Size size) {
    CandyPainter.paint(
      canvas,
      center: size.center(Offset.zero),
      radius: size.shortestSide * .43,
      identityIndex: identityIndex,
    );
  }

  @override
  bool shouldRepaint(_CandyIconPainter oldDelegate) =>
      oldDelegate.identityIndex != identityIndex;
}

class _PrecisionReadout extends StatelessWidget {
  const _PrecisionReadout({required this.game});

  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        game.precisionChain,
        game.precisionPasses,
        game.blueprintsCompleted,
        game.isDailyChallenge,
      ]),
      builder: (context, _) {
        final progress =
            game.precisionChain.value % ColorSwitchGame.precisionBlueprintSize;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (
                  var index = 0;
                  index < ColorSwitchGame.precisionBlueprintSize;
                  index++
                ) ...[
                  Opacity(
                    opacity: index < progress ? 1 : .18,
                    child: CustomPaint(
                      size: const Size.square(18),
                      painter: _ShapeIconPainter(index),
                    ),
                  ),
                  if (index < ColorSwitchGame.precisionBlueprintSize - 1)
                    const SizedBox(width: 5),
                ],
              ],
            ),
            const SizedBox(height: 4),
            Text(
              game.isDailyChallenge.value
                  ? context.l10n.dailyPrecisionGoal(
                    game.precisionPasses.value,
                    game.activeDailyChallenge!.targetPrecision,
                  )
                  : context.l10n.blueprintsBuilt(
                    game.blueprintsCompleted.value,
                  ),
              style: AppType.label.copyWith(
                color: Palette.textMuted.withValues(alpha: .78),
                fontSize: 10,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ShapeIconPainter extends CustomPainter {
  const _ShapeIconPainter(this.identityIndex);

  final int identityIndex;

  @override
  void paint(Canvas canvas, Size size) {
    ShapePainter.paint(
      canvas,
      center: size.center(Offset.zero),
      radius: size.shortestSide * .44,
      identityIndex: identityIndex,
    );
  }

  @override
  bool shouldRepaint(_ShapeIconPainter oldDelegate) =>
      oldDelegate.identityIndex != identityIndex;
}

class _HarvestReadout extends StatelessWidget {
  const _HarvestReadout({required this.game});

  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        game.harvestMask,
        game.fruitsCollected,
        game.basketsCompleted,
        game.isDailyChallenge,
      ]),
      builder: (context, _) {
        final daily = game.isDailyChallenge.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (
                  var index = 0;
                  index < ColorSwitchGame.harvestBasketSize;
                  index++
                ) ...[
                  Opacity(
                    opacity:
                        game.harvestMask.value & (1 << index) != 0 ? 1 : .2,
                    child: CustomPaint(
                      size: const Size.square(22),
                      painter: _FruitIconPainter(index),
                    ),
                  ),
                  if (index < ColorSwitchGame.harvestBasketSize - 1)
                    const SizedBox(width: 4),
                ],
              ],
            ),
            const SizedBox(height: 4),
            Text(
              daily
                  ? context.l10n.dailyHarvestGoal(
                    game.fruitsCollected.value,
                    game.activeDailyChallenge!.targetHarvest,
                  )
                  : context.l10n.basketsFilled(game.basketsCompleted.value),
              style: AppType.label.copyWith(
                color: Palette.textMuted.withValues(alpha: .78),
                fontSize: 10,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FruitIconPainter extends CustomPainter {
  const _FruitIconPainter(this.identityIndex);

  final int identityIndex;

  @override
  void paint(Canvas canvas, Size size) {
    FruitPainter.paint(
      canvas,
      center: size.center(Offset.zero),
      radius: size.shortestSide * .46,
      identityIndex: identityIndex,
    );
  }

  @override
  bool shouldRepaint(_FruitIconPainter oldDelegate) =>
      oldDelegate.identityIndex != identityIndex;
}

class _ComboReadout extends StatelessWidget {
  const _ComboReadout({required this.game});

  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: game.combo,
      builder:
          (context, combo, _) => ValueListenableBuilder<bool>(
            valueListenable: game.isDailyChallenge,
            builder:
                (context, daily, _) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (daily)
                      Text(
                        context.l10n.dailyChallengeGoal(
                          game.activeDailyChallenge!.targetScore,
                        ),
                        style: AppType.label.copyWith(
                          color: Palette.game[1].withValues(alpha: 0.72),
                          fontSize: 11,
                        ),
                      ),
                    AnimatedOpacity(
                      opacity: combo > 0 ? 1 : 0,
                      duration: const Duration(milliseconds: 160),
                      child: Text(
                        context.l10n.perfectCombo(game.multiplier.value, combo),
                        style: AppType.label.copyWith(
                          color: Palette.game[2].withValues(alpha: 0.82),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
          ),
    );
  }
}

/// The score, with a pop on every increment.
///
/// The pop is the only feedback for clearing an obstacle that is guaranteed to
/// be on screen — the audio cue may be toggled off and the obstacle itself is
/// already behind the player by then.
class _GhostPace extends StatelessWidget {
  const _GhostPace({required this.score, required this.target});

  final ValueNotifier<int> score;
  final int target;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 92,
    child: ValueListenableBuilder<int>(
      valueListenable: score,
      builder:
          (context, current, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                context.l10n.ghostTarget(target),
                overflow: TextOverflow.ellipsis,
                style: AppType.label.copyWith(fontSize: 8),
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: (current / target).clamp(0.0, 1.0),
                minHeight: 3,
                borderRadius: BorderRadius.circular(3),
                backgroundColor: Palette.textMuted.withValues(alpha: .18),
                color: Palette.game[1],
              ),
            ],
          ),
    ),
  );
}

class _Score extends StatefulWidget {
  const _Score({required this.score});

  final ValueNotifier<int> score;

  @override
  State<_Score> createState() => _ScoreState();
}

class _ScoreState extends State<_Score> with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    widget.score.addListener(_onScore);
  }

  void _onScore() {
    // Restarting rather than chaining: scores can land two frames apart at high
    // speed, and a queued animation would drift behind the number it describes.
    _pop.forward(from: 0);
  }

  @override
  void dispose() {
    widget.score.removeListener(_onScore);
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: widget.score,
      builder:
          (context, score, _) => AnimatedBuilder(
            animation: _pop,
            builder: (context, child) {
              // One hump: up to 1.18 at the halfway point, back to 1.
              final t = _pop.value;
              final scale = 1 + 0.18 * (t < 1 ? (1 - (2 * t - 1).abs()) : 0);
              return Transform.scale(scale: scale, child: child);
            },
            child: Text(
              '$score',
              style: AppType.display.copyWith(
                // Low opacity is not decoration: at full strength a three-digit
                // score in the middle of the column hides an approaching obstacle.
                color: Palette.text.withValues(alpha: 0.34),
                fontSize: 64,
              ),
            ),
          ),
    );
  }
}

class _TapToStart extends StatelessWidget {
  const _TapToStart();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 60),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.touch_app_rounded, color: Palette.textMuted, size: 28),
          const SizedBox(height: 8),
          Text(context.l10n.tapToStart, style: AppType.label),
        ],
      ),
    );
  }
}
