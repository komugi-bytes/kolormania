import '../data/progress_snapshot.dart';
import 'progression_content.dart';

class RunProgressInput {
  const RunProgressInput({
    required this.mode,
    required this.score,
    this.scoreProgress,
    this.completedRuns = 1,
    this.baseXp = 20,
    required this.obstacles,
    required this.collectibles,
    required this.signatureActions,
    required this.now,
  });

  final GameMode mode;
  final int score;
  final int? scoreProgress;
  final int completedRuns;
  final int baseXp;
  final int obstacles;
  final int collectibles;
  final int signatureActions;
  final DateTime now;

  int valueFor(ProgressMetric metric) => switch (metric) {
    ProgressMetric.score => scoreProgress ?? score,
    ProgressMetric.obstacles => obstacles,
    ProgressMetric.collectibles => collectibles,
    ProgressMetric.signatureActions => signatureActions,
    ProgressMetric.completedRuns => completedRuns,
  };
}

class RunProgressResult {
  const RunProgressResult({
    required this.update,
    required this.xpEarned,
    required this.newCollectionItemIds,
    required this.newJourneyRewardIds,
    required this.completedMissionIds,
    required this.newAchievementTierIds,
  });

  final ProgressUpdate update;
  final int xpEarned;
  final Set<String> newCollectionItemIds;
  final Set<String> newJourneyRewardIds;
  final Set<String> completedMissionIds;
  final Set<String> newAchievementTierIds;

  RunProgressResult merging(RunProgressResult other) => RunProgressResult(
    update: other.update,
    xpEarned: xpEarned + other.xpEarned,
    newCollectionItemIds: {
      ...newCollectionItemIds,
      ...other.newCollectionItemIds,
    },
    newJourneyRewardIds: {...newJourneyRewardIds, ...other.newJourneyRewardIds},
    completedMissionIds: {...completedMissionIds, ...other.completedMissionIds},
    newAchievementTierIds: {
      ...newAchievementTierIds,
      ...other.newAchievementTierIds,
    },
  );
}

/// Pure end-of-run evaluator. It makes rewards deterministic and straightforward
/// to test while the repository remains responsible only for atomic storage.
RunProgressResult evaluateRunProgress({
  required ProgressSnapshot before,
  required FlavorProgressionContent content,
  required RunProgressInput run,
}) {
  final missionIncrements = <String, int>{};
  final completedMissions = <String>{};
  var missionXp = 0;

  for (final mission in content.dailyMissions) {
    final key = '${dailyPeriodKey(run.now)}:${mission.id}';
    final target = rotatingMissionTarget(mission, run.now);
    final increment = run.valueFor(mission.metric);
    missionIncrements[key] = increment;
    if (before.progressForMission(key) < target &&
        before.progressForMission(key) + increment >= target &&
        !before.claimedMissionIds.contains(key)) {
      completedMissions.add(key);
      missionXp += mission.xpReward;
    }
  }
  final weekly = content.weeklyMission;
  final weeklyKey = '${weeklyPeriodKey(run.now)}:${weekly.id}';
  final weeklyTarget = rotatingMissionTarget(weekly, run.now, weekly: true);
  final weeklyIncrement = run.valueFor(weekly.metric);
  missionIncrements[weeklyKey] = weeklyIncrement;
  if (before.progressForMission(weeklyKey) < weeklyTarget &&
      before.progressForMission(weeklyKey) + weeklyIncrement >= weeklyTarget &&
      !before.claimedMissionIds.contains(weeklyKey)) {
    completedMissions.add(weeklyKey);
    missionXp += weekly.xpReward;
  }

  final baseXp =
      run.baseXp +
      (run.scoreProgress ?? run.score) * 3 +
      run.collectibles * 2 +
      run.signatureActions * 4;
  final xpEarned = baseXp + missionXp;
  final projectedLevel = (1 + (before.xp + xpEarned) ~/ xpPerPlayerLevel).clamp(
    1,
    maxPlayerLevel,
  );

  final projectedRuns = before.completedRuns + run.completedRuns;
  final projectedCollectibles = before.totalCollectibles + run.collectibles;
  final projectedSignatureActions =
      before.totalSignatureActions + run.signatureActions;
  final collectionUnlocks = <String>{};
  for (var index = 0; index < content.collection.length; index++) {
    final item = content.collection[index];
    if (!before.unlockedCollectionItemIds.contains(item.id) &&
        collectionRequirementMet(
          index: index,
          item: item,
          completedRuns: projectedRuns,
          totalCollectibles: projectedCollectibles,
          totalSignatureActions: projectedSignatureActions,
        )) {
      collectionUnlocks.add(item.id);
    }
  }
  final journeyUnlocks = {
    for (final milestone in content.milestones)
      if (milestone.level <= projectedLevel &&
          !before.claimedJourneyMilestoneRewardIds.contains(milestone.rewardId))
        milestone.rewardId,
  };

  final projectedTotals = <ProgressMetric, int>{
    ProgressMetric.score: run.score,
    ProgressMetric.obstacles: before.totalObstacles + run.obstacles,
    ProgressMetric.collectibles: before.totalCollectibles + run.collectibles,
    ProgressMetric.signatureActions:
        before.totalSignatureActions + run.signatureActions,
    ProgressMetric.completedRuns: projectedRuns,
  };
  final achievementTiers = <String, int>{};
  final newTierIds = <String>{};
  for (final achievement in content.achievements) {
    final value = projectedTotals[achievement.metric]!;
    var tier = 0;
    for (var index = 0; index < achievement.thresholds.length; index++) {
      if (value >= achievement.thresholds[index]) tier = index + 1;
    }
    if (tier > before.tierForAchievement(achievement.id)) {
      achievementTiers[achievement.id] = tier;
      for (
        var earned = before.tierForAchievement(achievement.id) + 1;
        earned <= tier;
        earned++
      ) {
        newTierIds.add('${achievement.id}:$earned');
      }
    }
  }

  return RunProgressResult(
    xpEarned: xpEarned,
    newCollectionItemIds: collectionUnlocks,
    newJourneyRewardIds: journeyUnlocks,
    completedMissionIds: completedMissions,
    newAchievementTierIds: newTierIds,
    update: ProgressUpdate(
      xpEarned: xpEarned,
      completedRuns: run.completedRuns,
      obstacles: run.obstacles,
      collectibles: run.collectibles,
      signatureActions: run.signatureActions,
      unlockedCollectionItemIds: collectionUnlocks,
      claimedJourneyMilestoneRewardIds: journeyUnlocks,
      modeScores: {run.mode: run.score},
      personalGhostScore: run.score,
      missionProgress: missionIncrements,
      claimedMissionIds: completedMissions,
      achievementTiers: achievementTiers,
      claimedAchievementIds: newTierIds,
    ),
  );
}

/// Collection discoveries are earned through play, not passively granted by
/// XP level. The three requirement families keep every flavor's collection
/// varied without adding flavor-specific persistence fields.
bool collectionRequirementMet({
  required int index,
  required CollectionItem item,
  required int completedRuns,
  required int totalCollectibles,
  required int totalSignatureActions,
}) => switch (index % 3) {
  0 => completedRuns >= 1 + index ~/ 3,
  1 => totalCollectibles >= mathMax(3, item.unlockLevel * 3),
  _ => totalSignatureActions >= mathMax(1, item.unlockLevel ~/ 2),
};

String dailyPeriodKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

String weeklyPeriodKey(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  final firstThursday = day.add(Duration(days: 4 - day.weekday));
  final yearStart = DateTime(firstThursday.year, 1, 1);
  final week = 1 + firstThursday.difference(yearStart).inDays ~/ 7;
  return '${firstThursday.year}-W${week.toString().padLeft(2, '0')}';
}

/// Varies mission targets by -10%, base, or +10% for each date/week. The same
/// period and mission ID always produce the same target, including offline.
int rotatingMissionTarget(
  MissionTemplate mission,
  DateTime date, {
  bool weekly = false,
}) {
  final period = weekly ? weeklyPeriodKey(date) : dailyPeriodKey(date);
  final seed = '$period:${mission.id}'.codeUnits.fold<int>(0, (a, b) => a + b);
  final percent = switch (seed % 3) {
    0 => 90,
    1 => 100,
    _ => 110,
  };
  return mathMax(1, (mission.target * percent / 100).round());
}

int mathMax(int a, int b) => a > b ? a : b;

int signatureActionsForVariant({
  required bool perfectCombo,
  required int perfectPasses,
  required bool harvestBasket,
  required int baskets,
  required bool precisionPass,
  required int precisePasses,
  required bool sugarRush,
  required int boostedClears,
  required bool packShield,
  required int rescues,
  required bool crystalForge,
  required int crowns,
  required bool orbitCadence,
  required int orbits,
}) {
  if (perfectCombo) return perfectPasses;
  if (harvestBasket) return baskets;
  if (precisionPass) return precisePasses;
  if (sugarRush) return boostedClears;
  if (packShield) return rescues;
  if (crystalForge) return crowns;
  if (orbitCadence) return orbits;
  return 0;
}
