import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/palette.dart';
import '../../app/game_variant.dart';
import '../../app/typography.dart';
import '../../data/progress_repository.dart';
import '../../game/color_switch_game.dart';
import '../../l10n/l10n.dart';
import '../../progression/progression_catalog.dart';
import '../../progression/progression_content.dart';
import '../../progression/progression_engine.dart';
import '../responsive_layout.dart';
import '../widgets/widgets.dart';

class ProgressionOverlay extends StatelessWidget {
  const ProgressionOverlay({required this.game, super.key});

  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = AppResponsiveLayout.fromConstraints(constraints);
        final isMedium = !layout.isCompact;
        final isExpanded = layout.isExpanded;
        return OverlayScrim(
          padding: EdgeInsets.symmetric(
            horizontal: isMedium ? 28 : 16,
            vertical: 16,
          ),
          child: OverlayPanel(
            key: const ValueKey('progression-panel'),
            maxWidth: isExpanded ? 980 : (isMedium ? 760 : 420),
            padding: const EdgeInsets.all(18),
            child: AnimatedBuilder(
              animation: game.progressionRevision,
              builder: (context, _) {
                final snapshot = game.progress.progressSnapshot;
                final content = progressionContentFor(game.variant);
                return ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height - 100,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _JourneyHeader(
                        snapshot: snapshot,
                        content: content,
                        game: game,
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _CollectionSection(
                                snapshot: snapshot,
                                content: content,
                                crossAxisCount:
                                    isExpanded ? 8 : (isMedium ? 6 : 4),
                              ),
                              const SizedBox(height: 18),
                              if (isMedium)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: _MissionSection(
                                        snapshot: snapshot,
                                        content: content,
                                      ),
                                    ),
                                    const SizedBox(width: 24),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          _AchievementSection(
                                            snapshot: snapshot,
                                            content: content,
                                          ),
                                          const SizedBox(height: 18),
                                          _MilestoneSection(
                                            snapshot: snapshot,
                                            content: content,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                )
                              else ...[
                                _MissionSection(
                                  snapshot: snapshot,
                                  content: content,
                                ),
                                const SizedBox(height: 18),
                                _AchievementSection(
                                  snapshot: snapshot,
                                  content: content,
                                ),
                                const SizedBox(height: 18),
                                _MilestoneSection(
                                  snapshot: snapshot,
                                  content: content,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      PrimaryButton(
                        label: context.l10n.backToMenu,
                        compact: true,
                        onPressed: game.toMenu,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _JourneyHeader extends StatelessWidget {
  const _JourneyHeader({
    required this.snapshot,
    required this.content,
    required this.game,
  });
  final ProgressSnapshot snapshot;
  final FlavorProgressionContent content;
  final ColorSwitchGame game;

  @override
  Widget build(BuildContext context) {
    final next =
        content.milestones
            .where((m) => m.level > snapshot.playerLevel)
            .firstOrNull;
    final progress =
        snapshot.playerLevel == maxPlayerLevel
            ? 1.0
            : snapshot.xpIntoLevel / xpPerPlayerLevel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${game.variant.displayName} · ${context.l10n.journey}',
                style: AppType.title.copyWith(fontSize: 23),
              ),
            ),
            Text(
              context.l10n.levelLabel(snapshot.playerLevel),
              style: AppType.label.copyWith(color: game.variant.color(1)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
          backgroundColor: Palette.textMuted.withValues(alpha: .15),
          color: game.variant.color(1),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text(
              context.l10n.xpProgress(
                snapshot.playerLevel == maxPlayerLevel
                    ? xpPerPlayerLevel
                    : snapshot.xpIntoLevel,
                xpPerPlayerLevel,
              ),
              style: AppType.label.copyWith(fontSize: 9),
            ),
            const Spacer(),
            if (next != null)
              Flexible(
                child: Text(
                  context.l10n.nextReward(context.l10n.levelReward(next.level)),
                  overflow: TextOverflow.ellipsis,
                  style: AppType.label.copyWith(fontSize: 9),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _CollectionSection extends StatelessWidget {
  const _CollectionSection({
    required this.snapshot,
    required this.content,
    required this.crossAxisCount,
  });
  final ProgressSnapshot snapshot;
  final FlavorProgressionContent content;
  final int crossAxisCount;
  @override
  Widget build(BuildContext context) {
    final unlocked =
        content.collection
            .where(
              (item) => snapshot.unlockedCollectionItemIds.contains(item.id),
            )
            .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          title: context.l10n.collection,
          detail: context.l10n.collectionProgress(
            unlocked,
            content.collection.length,
          ),
        ),
        const SizedBox(height: 9),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: .9,
            crossAxisSpacing: 7,
            mainAxisSpacing: 7,
          ),
          itemCount: content.collection.length,
          itemBuilder: (context, index) {
            final item = content.collection[index];
            final isUnlocked = snapshot.unlockedCollectionItemIds.contains(
              item.id,
            );
            return Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Palette.bgBottom.withValues(alpha: .5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isUnlocked ? item.symbol : '•',
                    style: const TextStyle(fontSize: 23),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    isUnlocked
                        ? context.l10n.discoveryNumber(index + 1)
                        : context.l10n.locked,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.label.copyWith(
                      fontSize: 7,
                      color: isUnlocked ? Palette.text : Palette.textMuted,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _MissionSection extends StatelessWidget {
  const _MissionSection({required this.snapshot, required this.content});
  final ProgressSnapshot snapshot;
  final FlavorProgressionContent content;
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: context.l10n.dailyMissions),
        const SizedBox(height: 7),
        for (final mission in content.dailyMissions)
          _MissionRow(
            mission: mission,
            target: rotatingMissionTarget(mission, now),
            current: snapshot.progressForMission(
              '${dailyPeriodKey(now)}:${mission.id}',
            ),
          ),
        const SizedBox(height: 10),
        _SectionTitle(title: context.l10n.weeklyMission),
        const SizedBox(height: 7),
        _MissionRow(
          mission: content.weeklyMission,
          target: rotatingMissionTarget(
            content.weeklyMission,
            now,
            weekly: true,
          ),
          current: snapshot.progressForMission(
            '${weeklyPeriodKey(now)}:${content.weeklyMission.id}',
          ),
        ),
      ],
    );
  }
}

class _MissionRow extends StatelessWidget {
  const _MissionRow({
    required this.mission,
    required this.current,
    required this.target,
  });
  final MissionTemplate mission;
  final int current;
  final int target;
  @override
  Widget build(BuildContext context) {
    final done = current >= target;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            done
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 18,
            color: done ? Palette.game[2] : Palette.textMuted,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              _localizedMetricGoal(context, mission.metric, target),
              style: AppType.body.copyWith(fontSize: 12),
            ),
          ),
          Text(
            done
                ? context.l10n.completed
                : context.l10n.missionProgress(
                  math.min(current, target),
                  target,
                ),
            style: AppType.label.copyWith(fontSize: 8),
          ),
        ],
      ),
    );
  }
}

class _AchievementSection extends StatelessWidget {
  const _AchievementSection({required this.snapshot, required this.content});
  final ProgressSnapshot snapshot;
  final FlavorProgressionContent content;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _SectionTitle(title: context.l10n.achievements),
      const SizedBox(height: 8),
      for (final achievement in content.achievements)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Icon(
                Icons.workspace_premium_rounded,
                color: _tierColor(snapshot.tierForAchievement(achievement.id)),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  _localizedMetricGoal(
                    context,
                    achievement.metric,
                    achievement.thresholds.last,
                  ),
                  style: AppType.body.copyWith(fontSize: 12),
                ),
              ),
              Text(
                '${snapshot.tierForAchievement(achievement.id)}/3',
                style: AppType.label,
              ),
            ],
          ),
        ),
    ],
  );
}

class _MilestoneSection extends StatelessWidget {
  const _MilestoneSection({required this.snapshot, required this.content});
  final ProgressSnapshot snapshot;
  final FlavorProgressionContent content;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _SectionTitle(title: context.l10n.journey),
      const SizedBox(height: 8),
      for (final milestone in content.milestones)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Icon(
                milestone.level <= snapshot.playerLevel
                    ? Icons.check_circle_rounded
                    : Icons.lock_outline_rounded,
                size: 17,
                color:
                    milestone.level <= snapshot.playerLevel
                        ? Palette.game[1]
                        : Palette.textMuted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.levelReward(milestone.level),
                  style: AppType.body.copyWith(fontSize: 12),
                ),
              ),
              Text(
                context.l10n.levelLabel(milestone.level),
                style: AppType.label.copyWith(fontSize: 8),
              ),
            ],
          ),
        ),
    ],
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.detail});
  final String title;
  final String? detail;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title.toUpperCase(),
          style: AppType.title.copyWith(fontSize: 14),
        ),
      ),
      if (detail != null)
        Text(detail!, style: AppType.label.copyWith(fontSize: 8)),
    ],
  );
}

Color _tierColor(int tier) => switch (tier) {
  1 => const Color(0xFFCD7F32),
  2 => const Color(0xFFC0C0C0),
  3 => const Color(0xFFFFD700),
  _ => Palette.textMuted,
};

String _localizedMetricGoal(
  BuildContext context,
  ProgressMetric metric,
  int target,
) => switch (metric) {
  ProgressMetric.score => context.l10n.missionScoreGoal(target),
  ProgressMetric.obstacles => context.l10n.missionObstacleGoal(target),
  ProgressMetric.collectibles => context.l10n.missionCollectibleGoal(target),
  ProgressMetric.signatureActions => context.l10n.missionSignatureGoal(target),
  ProgressMetric.completedRuns => context.l10n.missionRunGoal(target),
};
