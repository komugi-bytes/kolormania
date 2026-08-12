import '../../app/game_variant.dart';
import '../progression_content.dart';

/// Progression content for the three original game flavors.
///
/// IDs are deliberately flavor-prefixed because persistence stores them as
/// durable keys. Display copy can be localized independently without changing
/// a player's unlocks.
const Map<GameVariant, FlavorProgressionContent> coreFlavorProgressionContent =
    {
      GameVariant.colorFun: _colorFunContent,
      GameVariant.fruitFun: _fruitFunContent,
      GameVariant.shapeFun: _shapeFunContent,
    };

FlavorProgressionContent? coreProgressionContentFor(GameVariant variant) =>
    coreFlavorProgressionContent[variant];

const _colorFunContent = FlavorProgressionContent(
  variant: GameVariant.colorFun,
  journeyName: 'Rainbow Road',
  collectionName: 'Palette Album',
  milestones: [
    JourneyMilestone(
      level: 2,
      rewardId: 'colorfun_reward_pink_spark',
      rewardName: 'Pink Spark Trail',
    ),
    JourneyMilestone(
      level: 4,
      rewardId: 'colorfun_reward_cyan_glow',
      rewardName: 'Cyan Glow',
    ),
    JourneyMilestone(
      level: 6,
      rewardId: 'colorfun_reward_sunset_bar',
      rewardName: 'Sunset Color Bar',
    ),
    JourneyMilestone(
      level: 9,
      rewardId: 'colorfun_reward_neon_rings',
      rewardName: 'Neon Ring Trail',
    ),
    JourneyMilestone(
      level: 12,
      rewardId: 'colorfun_reward_prism_player',
      rewardName: 'Prism Player',
    ),
    JourneyMilestone(
      level: 15,
      rewardId: 'colorfun_reward_aurora_scene',
      rewardName: 'Aurora Scene',
    ),
    JourneyMilestone(
      level: 18,
      rewardId: 'colorfun_reward_comet_trail',
      rewardName: 'Color Comet Trail',
    ),
    JourneyMilestone(
      level: 22,
      rewardId: 'colorfun_reward_laser_bar',
      rewardName: 'Laser Color Bar',
    ),
    JourneyMilestone(
      level: 26,
      rewardId: 'colorfun_reward_rainbow_aura',
      rewardName: 'Rainbow Aura',
    ),
    JourneyMilestone(
      level: 30,
      rewardId: 'colorfun_reward_chroma_crown',
      rewardName: 'Chroma Crown',
    ),
  ],
  collection: [
    CollectionItem(
      id: 'colorfun_collection_rose',
      name: 'Rose Red',
      symbol: '●',
      unlockLevel: 1,
    ),
    CollectionItem(
      id: 'colorfun_collection_sun',
      name: 'Sun Yellow',
      symbol: '☀',
      unlockLevel: 2,
    ),
    CollectionItem(
      id: 'colorfun_collection_lagoon',
      name: 'Lagoon Blue',
      symbol: '≈',
      unlockLevel: 4,
    ),
    CollectionItem(
      id: 'colorfun_collection_leaf',
      name: 'Leaf Green',
      symbol: '♣',
      unlockLevel: 6,
    ),
    CollectionItem(
      id: 'colorfun_collection_grape',
      name: 'Grape Purple',
      symbol: '♦',
      unlockLevel: 8,
    ),
    CollectionItem(
      id: 'colorfun_collection_tangerine',
      name: 'Tangerine',
      symbol: '◐',
      unlockLevel: 10,
    ),
    CollectionItem(
      id: 'colorfun_collection_cotton_candy',
      name: 'Cotton Candy',
      symbol: '✿',
      unlockLevel: 13,
    ),
    CollectionItem(
      id: 'colorfun_collection_mint',
      name: 'Mint Flash',
      symbol: '✦',
      unlockLevel: 16,
    ),
    CollectionItem(
      id: 'colorfun_collection_indigo',
      name: 'Deep Indigo',
      symbol: '▲',
      unlockLevel: 19,
    ),
    CollectionItem(
      id: 'colorfun_collection_gold',
      name: 'Golden Glow',
      symbol: '★',
      unlockLevel: 22,
    ),
    CollectionItem(
      id: 'colorfun_collection_aurora',
      name: 'Aurora Blend',
      symbol: '∿',
      unlockLevel: 26,
    ),
    CollectionItem(
      id: 'colorfun_collection_rainbow',
      name: 'Perfect Rainbow',
      symbol: '◉',
      unlockLevel: 30,
    ),
  ],
  dailyMissions: [
    MissionTemplate(
      id: 'colorfun_daily_easy',
      metric: ProgressMetric.obstacles,
      target: 15,
      xpReward: 40,
      title: 'Clear 15 color gates',
    ),
    MissionTemplate(
      id: 'colorfun_daily_skill',
      metric: ProgressMetric.score,
      target: 500,
      xpReward: 65,
      title: 'Score 500 points',
    ),
    MissionTemplate(
      id: 'colorfun_daily_signature',
      metric: ProgressMetric.signatureActions,
      target: 6,
      xpReward: 90,
      title: 'Build a 6-match color combo',
    ),
  ],
  weeklyMission: MissionTemplate(
    id: 'colorfun_weekly_rainbow_run',
    metric: ProgressMetric.obstacles,
    target: 180,
    xpReward: 350,
    title: 'Clear 180 color gates',
  ),
  achievements: [
    AchievementTemplate(
      id: 'colorfun_achievement_gate_glider',
      metric: ProgressMetric.obstacles,
      thresholds: [100, 500, 1500],
      title: 'Gate Glider',
    ),
    AchievementTemplate(
      id: 'colorfun_achievement_combo_artist',
      metric: ProgressMetric.signatureActions,
      thresholds: [25, 150, 500],
      title: 'Combo Artist',
    ),
    AchievementTemplate(
      id: 'colorfun_achievement_highlighter',
      metric: ProgressMetric.score,
      thresholds: [1000, 10000, 50000],
      title: 'Highlighter',
    ),
  ],
);

const _fruitFunContent = FlavorProgressionContent(
  variant: GameVariant.fruitFun,
  journeyName: 'Orchard Adventure',
  collectionName: 'Recipe Book',
  milestones: [
    JourneyMilestone(
      level: 2,
      rewardId: 'fruitfun_reward_apple_trail',
      rewardName: 'Apple Pip Trail',
    ),
    JourneyMilestone(
      level: 4,
      rewardId: 'fruitfun_reward_leaf_basket',
      rewardName: 'Leaf Basket',
    ),
    JourneyMilestone(
      level: 6,
      rewardId: 'fruitfun_reward_citrus_splash',
      rewardName: 'Citrus Splash',
    ),
    JourneyMilestone(
      level: 9,
      rewardId: 'fruitfun_reward_berry_player',
      rewardName: 'Berry Player',
    ),
    JourneyMilestone(
      level: 12,
      rewardId: 'fruitfun_reward_picnic_scene',
      rewardName: 'Picnic Scene',
    ),
    JourneyMilestone(
      level: 15,
      rewardId: 'fruitfun_reward_smoothie_trail',
      rewardName: 'Smoothie Trail',
    ),
    JourneyMilestone(
      level: 18,
      rewardId: 'fruitfun_reward_tropical_basket',
      rewardName: 'Tropical Basket',
    ),
    JourneyMilestone(
      level: 22,
      rewardId: 'fruitfun_reward_harvest_glow',
      rewardName: 'Harvest Glow',
    ),
    JourneyMilestone(
      level: 26,
      rewardId: 'fruitfun_reward_golden_orchard',
      rewardName: 'Golden Orchard',
    ),
    JourneyMilestone(
      level: 30,
      rewardId: 'fruitfun_reward_master_chef',
      rewardName: 'Master Fruit Chef',
    ),
  ],
  collection: [
    CollectionItem(
      id: 'fruitfun_collection_apple',
      name: 'Crisp Apple',
      symbol: '🍎',
      unlockLevel: 1,
    ),
    CollectionItem(
      id: 'fruitfun_collection_banana',
      name: 'Sunny Banana',
      symbol: '🍌',
      unlockLevel: 2,
    ),
    CollectionItem(
      id: 'fruitfun_collection_orange',
      name: 'Juicy Orange',
      symbol: '🍊',
      unlockLevel: 4,
    ),
    CollectionItem(
      id: 'fruitfun_collection_grapes',
      name: 'Grape Bunch',
      symbol: '🍇',
      unlockLevel: 6,
    ),
    CollectionItem(
      id: 'fruitfun_collection_strawberry',
      name: 'Sweet Strawberry',
      symbol: '🍓',
      unlockLevel: 8,
    ),
    CollectionItem(
      id: 'fruitfun_collection_watermelon',
      name: 'Cool Watermelon',
      symbol: '🍉',
      unlockLevel: 10,
    ),
    CollectionItem(
      id: 'fruitfun_collection_cherries',
      name: 'Twin Cherries',
      symbol: '🍒',
      unlockLevel: 13,
    ),
    CollectionItem(
      id: 'fruitfun_collection_pineapple',
      name: 'Tropical Pineapple',
      symbol: '🍍',
      unlockLevel: 16,
    ),
    CollectionItem(
      id: 'fruitfun_collection_peach',
      name: 'Velvet Peach',
      symbol: '🍑',
      unlockLevel: 19,
    ),
    CollectionItem(
      id: 'fruitfun_collection_pear',
      name: 'Orchard Pear',
      symbol: '🍐',
      unlockLevel: 22,
    ),
    CollectionItem(
      id: 'fruitfun_collection_coconut',
      name: 'Island Coconut',
      symbol: '🥥',
      unlockLevel: 26,
    ),
    CollectionItem(
      id: 'fruitfun_collection_salad',
      name: 'Rainbow Fruit Salad',
      symbol: '🥗',
      unlockLevel: 30,
    ),
  ],
  dailyMissions: [
    MissionTemplate(
      id: 'fruitfun_daily_easy',
      metric: ProgressMetric.collectibles,
      target: 6,
      xpReward: 40,
      title: 'Collect 6 fruits',
    ),
    MissionTemplate(
      id: 'fruitfun_daily_skill',
      metric: ProgressMetric.obstacles,
      target: 20,
      xpReward: 65,
      title: 'Clear 20 orchard gates',
    ),
    MissionTemplate(
      id: 'fruitfun_daily_signature',
      metric: ProgressMetric.signatureActions,
      target: 3,
      xpReward: 90,
      title: 'Fill 3 harvest baskets',
    ),
  ],
  weeklyMission: MissionTemplate(
    id: 'fruitfun_weekly_harvest',
    metric: ProgressMetric.collectibles,
    target: 75,
    xpReward: 350,
    title: 'Gather 75 fruits',
  ),
  achievements: [
    AchievementTemplate(
      id: 'fruitfun_achievement_fruit_picker',
      metric: ProgressMetric.collectibles,
      thresholds: [50, 250, 1000],
      title: 'Fruit Picker',
    ),
    AchievementTemplate(
      id: 'fruitfun_achievement_basket_builder',
      metric: ProgressMetric.signatureActions,
      thresholds: [10, 75, 250],
      title: 'Basket Builder',
    ),
    AchievementTemplate(
      id: 'fruitfun_achievement_orchard_explorer',
      metric: ProgressMetric.completedRuns,
      thresholds: [10, 50, 200],
      title: 'Orchard Explorer',
    ),
  ],
);

const _shapeFunContent = FlavorProgressionContent(
  variant: GameVariant.shapeFun,
  journeyName: 'Geometry Quest',
  collectionName: 'Blueprint Gallery',
  milestones: [
    JourneyMilestone(
      level: 2,
      rewardId: 'shapefun_reward_dot_trail',
      rewardName: 'Dotted Trail',
    ),
    JourneyMilestone(
      level: 4,
      rewardId: 'shapefun_reward_triangle_player',
      rewardName: 'Triangle Player',
    ),
    JourneyMilestone(
      level: 6,
      rewardId: 'shapefun_reward_grid_glow',
      rewardName: 'Grid Glow',
    ),
    JourneyMilestone(
      level: 9,
      rewardId: 'shapefun_reward_hex_trail',
      rewardName: 'Hexagon Trail',
    ),
    JourneyMilestone(
      level: 12,
      rewardId: 'shapefun_reward_blueprint_scene',
      rewardName: 'Blueprint Scene',
    ),
    JourneyMilestone(
      level: 15,
      rewardId: 'shapefun_reward_prism_player',
      rewardName: 'Prism Player',
    ),
    JourneyMilestone(
      level: 18,
      rewardId: 'shapefun_reward_vector_trail',
      rewardName: 'Vector Trail',
    ),
    JourneyMilestone(
      level: 22,
      rewardId: 'shapefun_reward_fractal_glow',
      rewardName: 'Fractal Glow',
    ),
    JourneyMilestone(
      level: 26,
      rewardId: 'shapefun_reward_architect_scene',
      rewardName: 'Architect Scene',
    ),
    JourneyMilestone(
      level: 30,
      rewardId: 'shapefun_reward_geometry_master',
      rewardName: 'Geometry Master',
    ),
  ],
  collection: [
    CollectionItem(
      id: 'shapefun_collection_circle',
      name: 'Circle',
      symbol: '●',
      unlockLevel: 1,
    ),
    CollectionItem(
      id: 'shapefun_collection_triangle',
      name: 'Triangle',
      symbol: '▲',
      unlockLevel: 2,
    ),
    CollectionItem(
      id: 'shapefun_collection_square',
      name: 'Square',
      symbol: '■',
      unlockLevel: 4,
    ),
    CollectionItem(
      id: 'shapefun_collection_diamond',
      name: 'Diamond',
      symbol: '◆',
      unlockLevel: 6,
    ),
    CollectionItem(
      id: 'shapefun_collection_star',
      name: 'Star',
      symbol: '★',
      unlockLevel: 8,
    ),
    CollectionItem(
      id: 'shapefun_collection_pentagon',
      name: 'Pentagon',
      symbol: '⬟',
      unlockLevel: 10,
    ),
    CollectionItem(
      id: 'shapefun_collection_hexagon',
      name: 'Hexagon',
      symbol: '⬢',
      unlockLevel: 13,
    ),
    CollectionItem(
      id: 'shapefun_collection_octagon',
      name: 'Octagon',
      symbol: '🛑',
      unlockLevel: 16,
    ),
    CollectionItem(
      id: 'shapefun_collection_crescent',
      name: 'Crescent',
      symbol: '☾',
      unlockLevel: 19,
    ),
    CollectionItem(
      id: 'shapefun_collection_spiral',
      name: 'Spiral',
      symbol: '🌀',
      unlockLevel: 22,
    ),
    CollectionItem(
      id: 'shapefun_collection_cube',
      name: 'Cube',
      symbol: '▣',
      unlockLevel: 26,
    ),
    CollectionItem(
      id: 'shapefun_collection_prism',
      name: 'Master Prism',
      symbol: '✧',
      unlockLevel: 30,
    ),
  ],
  dailyMissions: [
    MissionTemplate(
      id: 'shapefun_daily_easy',
      metric: ProgressMetric.completedRuns,
      target: 2,
      xpReward: 40,
      title: 'Complete 2 blueprint runs',
    ),
    MissionTemplate(
      id: 'shapefun_daily_skill',
      metric: ProgressMetric.obstacles,
      target: 25,
      xpReward: 65,
      title: 'Clear 25 shape gates',
    ),
    MissionTemplate(
      id: 'shapefun_daily_signature',
      metric: ProgressMetric.signatureActions,
      target: 8,
      xpReward: 90,
      title: 'Make 8 precision passes',
    ),
  ],
  weeklyMission: MissionTemplate(
    id: 'shapefun_weekly_architect',
    metric: ProgressMetric.obstacles,
    target: 220,
    xpReward: 350,
    title: 'Clear 220 shape gates',
  ),
  achievements: [
    AchievementTemplate(
      id: 'shapefun_achievement_gate_solver',
      metric: ProgressMetric.obstacles,
      thresholds: [100, 500, 1500],
      title: 'Gate Solver',
    ),
    AchievementTemplate(
      id: 'shapefun_achievement_precision_architect',
      metric: ProgressMetric.signatureActions,
      thresholds: [25, 150, 500],
      title: 'Precision Architect',
    ),
    AchievementTemplate(
      id: 'shapefun_achievement_blueprint_veteran',
      metric: ProgressMetric.completedRuns,
      thresholds: [10, 50, 200],
      title: 'Blueprint Veteran',
    ),
  ],
);
