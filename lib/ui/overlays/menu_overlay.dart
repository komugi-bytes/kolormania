import 'package:flutter/material.dart';

import '../../app/game_variant.dart';
import '../../app/palette.dart';
import '../../app/typography.dart';
import '../../data/progress_repository.dart';
import '../../game/color_switch_game.dart';
import '../../logic/daily_challenge.dart';
import '../../l10n/l10n.dart';
import '../../progression/progression_catalog.dart';
import '../responsive_layout.dart';
import '../widgets/widgets.dart';

/// A shared interaction shell with a distinct art direction for every flavor.
class MenuOverlay extends StatefulWidget {
  const MenuOverlay({required this.game, super.key});

  final ColorSwitchGame game;

  @override
  State<MenuOverlay> createState() => _MenuOverlayState();
}

class _MenuOverlayState extends State<MenuOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  ColorSwitchGame get game => widget.game;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock
        ..stop()
        ..value = .18;
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final variant = game.variant;
    final accent = variant.color(variant.config.menu.accentIndex);
    return Stack(
      fit: StackFit.expand,
      children: [
        VariantMenuBackdrop(variant: variant, clock: _clock),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final layout = AppResponsiveLayout.fromConstraints(constraints);
              if (layout.usesSplitMenu) {
                return _buildSplitMenu(
                  context,
                  constraints: constraints,
                  layout: layout,
                  variant: variant,
                  accent: accent,
                );
              }
              final compact = constraints.maxHeight < 680;
              final topSpace =
                  compact
                      ? 2.0
                      : ((constraints.maxHeight - 720) / 2).clamp(4.0, 26.0);
              final menuHeight =
                  constraints.maxHeight < 540 ? 540.0 : constraints.maxHeight;
              return SingleChildScrollView(
                key: const ValueKey('menu-compact-layout'),
                padding: layout.pagePadding,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: SizedBox(
                      height: menuHeight,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: topSpace),
                          Align(
                            alignment: Alignment.centerRight,
                            child: StarChip(
                              count: game.progress.stars,
                              compact: true,
                              animate: false,
                            ),
                          ),
                          VariantMenuHero(
                            variant: variant,
                            clock: _clock,
                            height: compact ? 88 : 150,
                          ),
                          _Wordmark(
                            variant: variant,
                            accent: accent,
                            compact: compact,
                          ),
                          SizedBox(height: compact ? 4 : 8),
                          Text(
                            localizedMenuTagline(context.l10n, variant),
                            textAlign: TextAlign.center,
                            style: AppType.body.copyWith(
                              color: Palette.textMuted,
                              fontSize: 14,
                            ),
                          ),
                          SizedBox(height: compact ? 8 : 14),
                          _BestScore(
                            best: game.progress.bestScore,
                            variant: variant,
                            compact: compact,
                            game: game,
                          ),
                          SizedBox(height: compact ? 10 : 18),
                          PrimaryButton(
                            label: context.l10n.play,
                            icon: Icons.play_arrow_rounded,
                            color: accent,
                            compact: compact,
                            onPressed: game.startRun,
                          ),
                          if (variant.config.dailyChallengeEnabled) ...[
                            SizedBox(height: compact ? 8 : 12),
                            _DailyMissionCard(
                              variant: variant,
                              challenge: DailyChallenge.today(),
                              compact: compact,
                              onPressed: game.startDailyChallenge,
                            ),
                          ],
                          const Spacer(),
                          _MenuNavigation(game: game, compact: compact),
                          SizedBox(height: compact ? 6 : 14),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSplitMenu(
    BuildContext context, {
    required BoxConstraints constraints,
    required AppResponsiveLayout layout,
    required GameVariant variant,
    required Color accent,
  }) {
    final availableHeight = constraints.maxHeight - layout.pagePadding.vertical;
    return SingleChildScrollView(
      key: const ValueKey('menu-split-layout'),
      padding: layout.pagePadding,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: availableHeight.clamp(0, double.infinity),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: layout.contentMaxWidth),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 11,
                  child: Column(
                    key: const ValueKey('menu-identity-column'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      VariantMenuHero(
                        variant: variant,
                        clock: _clock,
                        height: layout.menuHeroHeight,
                      ),
                      _Wordmark(
                        variant: variant,
                        accent: accent,
                        compact: false,
                      ),
                      const SizedBox(height: 12),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: Text(
                          localizedMenuTagline(context.l10n, variant),
                          textAlign: TextAlign.center,
                          style: AppType.body.copyWith(
                            color: Palette.textMuted,
                            fontSize: layout.isExpanded ? 16 : 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: layout.columnGap),
                Expanded(
                  flex: 9,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: Column(
                      key: const ValueKey('menu-action-column'),
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: StarChip(
                            count: game.progress.stars,
                            compact: false,
                            animate: false,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _BestScore(
                          best: game.progress.bestScore,
                          variant: variant,
                          compact: false,
                          game: game,
                        ),
                        const SizedBox(height: 20),
                        PrimaryButton(
                          label: context.l10n.play,
                          icon: Icons.play_arrow_rounded,
                          color: accent,
                          onPressed: game.startRun,
                        ),
                        if (variant.config.dailyChallengeEnabled) ...[
                          const SizedBox(height: 14),
                          _DailyMissionCard(
                            variant: variant,
                            challenge: DailyChallenge.today(),
                            compact: false,
                            onPressed: game.startDailyChallenge,
                          ),
                        ],
                        const SizedBox(height: 24),
                        _MenuNavigation(game: game, compact: false, wrap: true),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark({
    required this.variant,
    required this.accent,
    required this.compact,
  });

  final GameVariant variant;
  final Color accent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          variant.wordmarkFirst,
          textAlign: TextAlign.center,
          style: AppType.display.copyWith(
            fontSize: compact ? 34 : 43,
            letterSpacing: 2,
          ),
        ),
        Text(
          'FUN',
          textAlign: TextAlign.center,
          style: AppType.title.copyWith(
            color: accent,
            fontSize: compact ? 17 : 23,
            letterSpacing: compact ? 8 : 11,
          ),
        ),
      ],
    );
  }
}

class _BestScore extends StatelessWidget {
  const _BestScore({
    required this.best,
    required this.variant,
    required this.compact,
    required this.game,
  });

  final int best;
  final GameVariant variant;
  final bool compact;
  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    final scoreContent =
        best <= 0
            ? Text(
              context.l10n.tapPlayToBegin,
              textAlign: TextAlign.center,
              style: AppType.label,
            )
            : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(context.l10n.best, style: AppType.label),
                const SizedBox(width: 10),
                Text('$best', style: AppType.title.copyWith(fontSize: 25)),
              ],
            );
    final progression = progressionContentFor(variant);
    final snapshot = game.progress.progressSnapshot;
    final earnedBadge =
        progression.milestones
            .where(
              (milestone) => snapshot.claimedJourneyMilestoneRewardIds.contains(
                milestone.rewardId,
              ),
            )
            .lastOrNull;
    return _MenuSurface(
      variant: variant,
      padding: EdgeInsets.all(compact ? 9 : 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          scoreContent,
          if (earnedBadge != null) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.workspace_premium_rounded,
                  size: 14,
                  color: variant.color(1),
                ),
                const SizedBox(width: 5),
                Text(
                  context.l10n.levelReward(earnedBadge.level),
                  style: AppType.label.copyWith(fontSize: 8),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DailyMissionCard extends StatelessWidget {
  const _DailyMissionCard({
    required this.variant,
    required this.challenge,
    required this.compact,
    required this.onPressed,
  });

  final GameVariant variant;
  final DailyChallenge challenge;
  final bool compact;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final accent = variant.color(variant.config.menu.accentIndex);
    return Semantics(
      button: true,
      label: context.l10n.dailyChallenge,
      child: PressScale(
        onPressed: onPressed,
        child: _MenuSurface(
          variant: variant,
          padding: EdgeInsets.symmetric(
            horizontal: 18,
            vertical: compact ? 9 : 13,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: .16),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.calendar_month_rounded,
                  color: accent,
                  size: 21,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.dailyChallenge,
                      style: AppType.title.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      localizedDailyMenuGoal(context.l10n, variant, challenge),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.label.copyWith(
                        color: Palette.textMuted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuNavigation extends StatelessWidget {
  const _MenuNavigation({
    required this.game,
    required this.compact,
    this.wrap = false,
  });

  final ColorSwitchGame game;
  final bool compact;
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    final actions = [
      _MenuNavAction(
        icon: Icons.sports_esports_rounded,
        label: context.l10n.chooseMode,
        compact: compact,
        wide: wrap,
        onPressed: game.toModeSelect,
      ),
      _MenuNavAction(
        icon: Icons.emoji_events_rounded,
        label: context.l10n.progress,
        compact: compact,
        wide: wrap,
        onPressed: game.toProgression,
      ),
      _MenuNavAction(
        icon: Icons.storefront_rounded,
        label: context.l10n.shop,
        compact: compact,
        wide: wrap,
        onPressed: game.toShop,
      ),
      _MenuNavAction(
        icon: Icons.help_outline_rounded,
        label: context.l10n.howToPlayAction,
        compact: compact,
        wide: wrap,
        onPressed: game.toHowTo,
      ),
      _MenuNavAction(
        icon: Icons.settings_rounded,
        label: context.l10n.settingsAction,
        compact: compact,
        wide: wrap,
        onPressed: game.toSettings,
      ),
    ];
    if (wrap) {
      return Wrap(
        key: const ValueKey('menu-navigation-wrap'),
        alignment: WrapAlignment.center,
        runAlignment: WrapAlignment.center,
        runSpacing: 14,
        children: actions,
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: actions,
      ),
    );
  }
}

class _MenuNavAction extends StatelessWidget {
  const _MenuNavAction({
    required this.icon,
    required this.label,
    required this.compact,
    this.wide = false,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool compact;
  final bool wide;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: wide ? 92 : 78,
      child: Column(
        children: [
          IconActionButton(
            icon: icon,
            semanticLabel: label,
            size: compact ? 40 : 44,
            onPressed: onPressed,
          ),
          const SizedBox(height: 6),
          ExcludeSemantics(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppType.label.copyWith(fontSize: 9),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuSurface extends StatelessWidget {
  const _MenuSurface({
    required this.variant,
    required this.child,
    required this.padding,
  });

  final GameVariant variant;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final presentation = variant.config.menu;
    final accent = variant.color(presentation.accentIndex);
    final radius = switch (presentation.surfaceStyle) {
      MenuSurfaceStyle.neonGlass => 24.0,
      MenuSurfaceStyle.organic => 30.0,
      MenuSurfaceStyle.technical => 8.0,
      MenuSurfaceStyle.glossy => 32.0,
      MenuSurfaceStyle.woodland => 22.0,
      MenuSurfaceStyle.faceted => 10.0,
      MenuSurfaceStyle.cockpit => 16.0,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Palette.surface.withValues(alpha: .9),
            accent.withValues(alpha: .08),
          ],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: accent.withValues(alpha: .26)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: .08),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
