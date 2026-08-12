import '../app/game_variant.dart';

/// A stat that can advance a rotating mission or a permanent achievement.
enum ProgressMetric {
  score,
  obstacles,
  collectibles,
  signatureActions,
  completedRuns,
}

/// The modes available to every flavor. Their rules are applied by the game
/// shell; content keeps only the player-facing progression attached to them.
enum GameMode { classic, sprint, precision, zen, oneLife }

class JourneyMilestone {
  const JourneyMilestone({
    required this.level,
    required this.rewardId,
    required this.rewardName,
  });

  final int level;
  final String rewardId;
  final String rewardName;
}

class CollectionItem {
  const CollectionItem({
    required this.id,
    required this.name,
    required this.symbol,
    required this.unlockLevel,
  });

  final String id;
  final String name;
  final String symbol;
  final int unlockLevel;
}

class MissionTemplate {
  const MissionTemplate({
    required this.id,
    required this.metric,
    required this.target,
    required this.xpReward,
    required this.title,
  });

  final String id;
  final ProgressMetric metric;
  final int target;
  final int xpReward;
  final String title;
}

class AchievementTemplate {
  const AchievementTemplate({
    required this.id,
    required this.metric,
    required this.thresholds,
    required this.title,
  });

  final String id;
  final ProgressMetric metric;
  final List<int> thresholds;
  final String title;
}

/// Authored retention content for one flavor. Keeping it data-only lets every
/// flavor share persistence and UI without accumulating variant checks there.
class FlavorProgressionContent {
  const FlavorProgressionContent({
    required this.variant,
    required this.journeyName,
    required this.collectionName,
    required this.milestones,
    required this.collection,
    required this.dailyMissions,
    required this.weeklyMission,
    required this.achievements,
  });

  final GameVariant variant;
  final String journeyName;
  final String collectionName;
  final List<JourneyMilestone> milestones;
  final List<CollectionItem> collection;
  final List<MissionTemplate> dailyMissions;
  final MissionTemplate weeklyMission;
  final List<AchievementTemplate> achievements;
}
