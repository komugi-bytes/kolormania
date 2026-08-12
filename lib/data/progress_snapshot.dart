import 'dart:collection';

import '../progression/progression_content.dart';

/// XP required for each player level. Level 1 starts at zero XP.
const int xpPerPlayerLevel = 250;

/// The current journey is intentionally finite; XP is still retained after
/// this level so a future update can raise the cap without losing progress.
const int maxPlayerLevel = 50;

/// An immutable, complete view of long-term engagement progress.
class ProgressSnapshot {
  ProgressSnapshot({
    this.xp = 0,
    this.completedRuns = 0,
    this.totalObstacles = 0,
    this.totalCollectibles = 0,
    this.totalSignatureActions = 0,
    Set<String> unlockedCollectionItemIds = const <String>{},
    Set<String> claimedJourneyMilestoneRewardIds = const <String>{},
    Map<GameMode, int> modeBestScores = const <GameMode, int>{},
    this.personalBestGhostScore = 0,
    Map<String, int> missionProgress = const <String, int>{},
    Set<String> claimedMissionIds = const <String>{},
    Map<String, int> achievementTiers = const <String, int>{},
    Set<String> claimedAchievementIds = const <String>{},
  }) : assert(xp >= 0),
       assert(completedRuns >= 0),
       assert(totalObstacles >= 0),
       assert(totalCollectibles >= 0),
       assert(totalSignatureActions >= 0),
       assert(personalBestGhostScore >= 0),
       unlockedCollectionItemIds = UnmodifiableSetView(
         Set<String>.of(unlockedCollectionItemIds),
       ),
       claimedJourneyMilestoneRewardIds = UnmodifiableSetView(
         Set<String>.of(claimedJourneyMilestoneRewardIds),
       ),
       modeBestScores = UnmodifiableMapView(
         Map<GameMode, int>.of(modeBestScores),
       ),
       missionProgress = UnmodifiableMapView(
         Map<String, int>.of(missionProgress),
       ),
       claimedMissionIds = UnmodifiableSetView(
         Set<String>.of(claimedMissionIds),
       ),
       achievementTiers = UnmodifiableMapView(
         Map<String, int>.of(achievementTiers),
       ),
       claimedAchievementIds = UnmodifiableSetView(
         Set<String>.of(claimedAchievementIds),
       );

  static ProgressSnapshot get initial => ProgressSnapshot();

  final int xp;
  final int completedRuns;
  final int totalObstacles;
  final int totalCollectibles;
  final int totalSignatureActions;
  final Set<String> unlockedCollectionItemIds;
  final Set<String> claimedJourneyMilestoneRewardIds;
  final Map<GameMode, int> modeBestScores;
  final int personalBestGhostScore;

  /// Progress keyed by a stable period + mission id, for example
  /// `2026-08-12:collect_8` or `2026-W33:complete_20`.
  final Map<String, int> missionProgress;
  final Set<String> claimedMissionIds;

  /// Highest earned tier per achievement id. Zero means no tier was earned.
  final Map<String, int> achievementTiers;
  final Set<String> claimedAchievementIds;

  int get playerLevel => (1 + xp ~/ xpPerPlayerLevel).clamp(1, maxPlayerLevel);

  int get xpIntoLevel =>
      playerLevel == maxPlayerLevel ? 0 : xp % xpPerPlayerLevel;

  int get xpForNextLevel =>
      playerLevel == maxPlayerLevel ? 0 : xpPerPlayerLevel - xpIntoLevel;

  int bestScoreFor(GameMode mode) => modeBestScores[mode] ?? 0;

  int progressForMission(String periodMissionId) =>
      missionProgress[periodMissionId] ?? 0;

  int tierForAchievement(String achievementId) =>
      achievementTiers[achievementId] ?? 0;

  /// Returns this snapshot with [update] merged using the repository contract.
  ProgressSnapshot applying(ProgressUpdate update) {
    final Map<GameMode, int> scores = Map<GameMode, int>.of(modeBestScores);
    for (final MapEntry<GameMode, int> entry in update.modeScores.entries) {
      if (entry.value < 0) continue;
      final int current = scores[entry.key] ?? 0;
      if (entry.value > current) scores[entry.key] = entry.value;
    }

    final Map<String, int> missions = Map<String, int>.of(missionProgress);
    final activeMissionPeriods = <String>{
      for (final key in update.missionProgress.keys)
        if (key.contains(':') && key.split(':').first.trim().isNotEmpty)
          key.split(':').first,
    };
    if (activeMissionPeriods.isNotEmpty) {
      missions.removeWhere(
        (key, _) =>
            !activeMissionPeriods.any((period) => key.startsWith('$period:')),
      );
    }
    for (final MapEntry<String, int> entry in update.missionProgress.entries) {
      if (entry.key.trim().isEmpty || entry.value <= 0) continue;
      missions[entry.key] = (missions[entry.key] ?? 0) + entry.value;
    }

    final Map<String, int> tiers = Map<String, int>.of(achievementTiers);
    for (final MapEntry<String, int> entry in update.achievementTiers.entries) {
      if (entry.key.trim().isEmpty || entry.value < 0) continue;
      final int current = tiers[entry.key] ?? 0;
      if (entry.value > current) tiers[entry.key] = entry.value;
    }

    final claimedMissions = <String>{
      ...claimedMissionIds,
      ..._validIds(update.claimedMissionIds),
    };
    if (activeMissionPeriods.isNotEmpty) {
      claimedMissions.removeWhere(
        (key) =>
            !activeMissionPeriods.any((period) => key.startsWith('$period:')),
      );
    }

    final int? ghost = update.personalGhostScore;
    return ProgressSnapshot(
      xp: xp + _positiveOrZero(update.xpEarned),
      completedRuns: completedRuns + _positiveOrZero(update.completedRuns),
      totalObstacles: totalObstacles + _positiveOrZero(update.obstacles),
      totalCollectibles:
          totalCollectibles + _positiveOrZero(update.collectibles),
      totalSignatureActions:
          totalSignatureActions + _positiveOrZero(update.signatureActions),
      unlockedCollectionItemIds: <String>{
        ...unlockedCollectionItemIds,
        ..._validIds(update.unlockedCollectionItemIds),
      },
      claimedJourneyMilestoneRewardIds: <String>{
        ...claimedJourneyMilestoneRewardIds,
        ..._validIds(update.claimedJourneyMilestoneRewardIds),
      },
      modeBestScores: scores,
      personalBestGhostScore:
          ghost != null && ghost > personalBestGhostScore
              ? ghost
              : personalBestGhostScore,
      missionProgress: missions,
      claimedMissionIds: claimedMissions,
      achievementTiers: tiers,
      claimedAchievementIds: <String>{
        ...claimedAchievementIds,
        ..._validIds(update.claimedAchievementIds),
      },
    );
  }

  Map<String, Object> toJson() => <String, Object>{
    'version': 1,
    'xp': xp,
    'completedRuns': completedRuns,
    'totalObstacles': totalObstacles,
    'totalCollectibles': totalCollectibles,
    'totalSignatureActions': totalSignatureActions,
    'unlockedCollectionItemIds': unlockedCollectionItemIds.toList(),
    'claimedJourneyMilestoneRewardIds':
        claimedJourneyMilestoneRewardIds.toList(),
    'modeBestScores': <String, int>{
      for (final MapEntry<GameMode, int> entry in modeBestScores.entries)
        entry.key.name: entry.value,
    },
    'personalBestGhostScore': personalBestGhostScore,
    'missionProgress': missionProgress,
    'claimedMissionIds': claimedMissionIds.toList(),
    'achievementTiers': achievementTiers,
    'claimedAchievementIds': claimedAchievementIds.toList(),
  };

  /// Parses a persisted snapshot and drops malformed fields individually.
  /// A corrupt field never prevents the rest of the player's progress loading.
  factory ProgressSnapshot.fromJson(Object? json) {
    if (json is! Map) return ProgressSnapshot.initial;

    final Map<GameMode, int> scores = <GameMode, int>{};
    final Object? rawScores = json['modeBestScores'];
    if (rawScores is Map) {
      for (final MapEntry<Object?, Object?> entry in rawScores.entries) {
        final GameMode? mode = _gameModeNamed(entry.key);
        final int? score = _nonNegativeInt(entry.value);
        if (mode != null && score != null) scores[mode] = score;
      }
    }

    return ProgressSnapshot(
      xp: _nonNegativeInt(json['xp']) ?? 0,
      completedRuns: _nonNegativeInt(json['completedRuns']) ?? 0,
      totalObstacles: _nonNegativeInt(json['totalObstacles']) ?? 0,
      totalCollectibles: _nonNegativeInt(json['totalCollectibles']) ?? 0,
      totalSignatureActions:
          _nonNegativeInt(json['totalSignatureActions']) ?? 0,
      unlockedCollectionItemIds: _stringSet(json['unlockedCollectionItemIds']),
      claimedJourneyMilestoneRewardIds: _stringSet(
        json['claimedJourneyMilestoneRewardIds'],
      ),
      modeBestScores: scores,
      personalBestGhostScore:
          _nonNegativeInt(json['personalBestGhostScore']) ?? 0,
      missionProgress: _countMap(json['missionProgress']),
      claimedMissionIds: _stringSet(json['claimedMissionIds']),
      achievementTiers: _countMap(json['achievementTiers']),
      claimedAchievementIds: _stringSet(json['claimedAchievementIds']),
    );
  }
}

/// Additive/max/union changes recorded together at the end of a run or when a
/// reward is claimed. Invalid negative values are ignored by repositories.
class ProgressUpdate {
  const ProgressUpdate({
    this.xpEarned = 0,
    this.completedRuns = 0,
    this.obstacles = 0,
    this.collectibles = 0,
    this.signatureActions = 0,
    this.unlockedCollectionItemIds = const <String>{},
    this.claimedJourneyMilestoneRewardIds = const <String>{},
    this.modeScores = const <GameMode, int>{},
    this.personalGhostScore,
    this.missionProgress = const <String, int>{},
    this.claimedMissionIds = const <String>{},
    this.achievementTiers = const <String, int>{},
    this.claimedAchievementIds = const <String>{},
  });

  final int xpEarned;
  final int completedRuns;
  final int obstacles;
  final int collectibles;
  final int signatureActions;
  final Set<String> unlockedCollectionItemIds;
  final Set<String> claimedJourneyMilestoneRewardIds;
  final Map<GameMode, int> modeScores;
  final int? personalGhostScore;
  final Map<String, int> missionProgress;
  final Set<String> claimedMissionIds;
  final Map<String, int> achievementTiers;
  final Set<String> claimedAchievementIds;

  /// Convenience constructor for the common one-completed-run transaction.
  factory ProgressUpdate.run({
    required GameMode mode,
    required int score,
    required int xpEarned,
    int obstacles = 0,
    int collectibles = 0,
    int signatureActions = 0,
    Map<String, int> missionProgress = const <String, int>{},
    Map<String, int> achievementTiers = const <String, int>{},
  }) => ProgressUpdate(
    xpEarned: xpEarned,
    completedRuns: 1,
    obstacles: obstacles,
    collectibles: collectibles,
    signatureActions: signatureActions,
    modeScores: <GameMode, int>{mode: score},
    personalGhostScore: score,
    missionProgress: missionProgress,
    achievementTiers: achievementTiers,
  );
}

int? _nonNegativeInt(Object? value) =>
    value is int && value >= 0 ? value : null;

Set<String> _stringSet(Object? value) {
  if (value is! List) return <String>{};
  return <String>{
    for (final Object? item in value)
      if (item is String && item.trim().isNotEmpty) item,
  };
}

Map<String, int> _countMap(Object? value) {
  if (value is! Map) return <String, int>{};
  return <String, int>{
    for (final MapEntry<Object?, Object?> entry in value.entries)
      if (entry.key is String &&
          (entry.key! as String).trim().isNotEmpty &&
          _nonNegativeInt(entry.value) != null)
        entry.key! as String: _nonNegativeInt(entry.value)!,
  };
}

GameMode? _gameModeNamed(Object? name) {
  if (name is! String) return null;
  for (final GameMode mode in GameMode.values) {
    if (mode.name == name) return mode;
  }
  return null;
}

int _positiveOrZero(int value) => value > 0 ? value : 0;

Iterable<String> _validIds(Iterable<String> ids) =>
    ids.where((String id) => id.trim().isNotEmpty);
