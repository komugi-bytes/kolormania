import '../../app/game_variant.dart';
import '../progression_content.dart';

const candyFunProgressionContent = FlavorProgressionContent(
  variant: GameVariant.candyFun,
  journeyName: 'Sweet Street',
  collectionName: 'Candy Jar',
  milestones: [
    JourneyMilestone(
      level: 2,
      rewardId: 'candyfun.journey.sprinkle_trail',
      rewardName: 'Sprinkle Trail',
    ),
    JourneyMilestone(
      level: 4,
      rewardId: 'candyfun.journey.mint_wrapper',
      rewardName: 'Mint Wrapper',
    ),
    JourneyMilestone(
      level: 7,
      rewardId: 'candyfun.journey.gumdrop_glow',
      rewardName: 'Gumdrop Glow',
    ),
    JourneyMilestone(
      level: 10,
      rewardId: 'candyfun.journey.caramel_sky',
      rewardName: 'Caramel Sky',
    ),
    JourneyMilestone(
      level: 13,
      rewardId: 'candyfun.journey.wafer_wings',
      rewardName: 'Wafer Wings',
    ),
    JourneyMilestone(
      level: 16,
      rewardId: 'candyfun.journey.lollipop_lane',
      rewardName: 'Lollipop Lane',
    ),
    JourneyMilestone(
      level: 20,
      rewardId: 'candyfun.journey.fizzy_aura',
      rewardName: 'Fizzy Aura',
    ),
    JourneyMilestone(
      level: 23,
      rewardId: 'candyfun.journey.chocolate_castle',
      rewardName: 'Chocolate Castle',
    ),
    JourneyMilestone(
      level: 26,
      rewardId: 'candyfun.journey.rainbow_sugar',
      rewardName: 'Rainbow Sugar',
    ),
    JourneyMilestone(
      level: 30,
      rewardId: 'candyfun.journey.master_confectioner',
      rewardName: 'Master Confectioner',
    ),
  ],
  collection: [
    CollectionItem(
      id: 'candyfun.collection.peppermint',
      name: 'Peppermint',
      symbol: '🍬',
      unlockLevel: 1,
    ),
    CollectionItem(
      id: 'candyfun.collection.lollipop',
      name: 'Lollipop',
      symbol: '🍭',
      unlockLevel: 2,
    ),
    CollectionItem(
      id: 'candyfun.collection.chocolate',
      name: 'Chocolate Bar',
      symbol: '🍫',
      unlockLevel: 4,
    ),
    CollectionItem(
      id: 'candyfun.collection.cookie',
      name: 'Sugar Cookie',
      symbol: '🍪',
      unlockLevel: 6,
    ),
    CollectionItem(
      id: 'candyfun.collection.cupcake',
      name: 'Cloud Cupcake',
      symbol: '🧁',
      unlockLevel: 8,
    ),
    CollectionItem(
      id: 'candyfun.collection.doughnut',
      name: 'Glazed Doughnut',
      symbol: '🍩',
      unlockLevel: 11,
    ),
    CollectionItem(
      id: 'candyfun.collection.honey',
      name: 'Honey Pot',
      symbol: '🍯',
      unlockLevel: 14,
    ),
    CollectionItem(
      id: 'candyfun.collection.custard',
      name: 'Golden Custard',
      symbol: '🍮',
      unlockLevel: 17,
    ),
    CollectionItem(
      id: 'candyfun.collection.shortcake',
      name: 'Berry Shortcake',
      symbol: '🍰',
      unlockLevel: 20,
    ),
    CollectionItem(
      id: 'candyfun.collection.ice_cream',
      name: 'Starlight Ice Cream',
      symbol: '🍦',
      unlockLevel: 23,
    ),
    CollectionItem(
      id: 'candyfun.collection.candy_apple',
      name: 'Candy Apple',
      symbol: '🍎',
      unlockLevel: 26,
    ),
    CollectionItem(
      id: 'candyfun.collection.celebration_cake',
      name: 'Celebration Cake',
      symbol: '🎂',
      unlockLevel: 30,
    ),
  ],
  dailyMissions: [
    MissionTemplate(
      id: 'candyfun.daily.easy.two_treat_runs',
      metric: ProgressMetric.completedRuns,
      target: 2,
      xpReward: 80,
      title: 'Finish two treat runs',
    ),
    MissionTemplate(
      id: 'candyfun.daily.skill.clear_wrappers',
      metric: ProgressMetric.obstacles,
      target: 30,
      xpReward: 120,
      title: 'Clear 30 candy wrappers',
    ),
    MissionTemplate(
      id: 'candyfun.daily.signature.sugar_rush',
      metric: ProgressMetric.signatureActions,
      target: 5,
      xpReward: 160,
      title: 'Trigger five Sugar Rushes',
    ),
  ],
  weeklyMission: MissionTemplate(
    id: 'candyfun.weekly.collect_sweets',
    metric: ProgressMetric.collectibles,
    target: 80,
    xpReward: 600,
    title: 'Collect 80 sweets this week',
  ),
  achievements: [
    AchievementTemplate(
      id: 'candyfun.achievement.sugar_rush_master',
      metric: ProgressMetric.signatureActions,
      thresholds: [25, 100, 300],
      title: 'Sugar Rush Master',
    ),
    AchievementTemplate(
      id: 'candyfun.achievement.candy_collector',
      metric: ProgressMetric.collectibles,
      thresholds: [100, 500, 1500],
      title: 'Candy Collector',
    ),
    AchievementTemplate(
      id: 'candyfun.achievement.sweet_survivor',
      metric: ProgressMetric.obstacles,
      thresholds: [250, 1000, 3000],
      title: 'Sweet Survivor',
    ),
  ],
);

const animalFunProgressionContent = FlavorProgressionContent(
  variant: GameVariant.animalFun,
  journeyName: 'Wildlife Trail',
  collectionName: 'Rescue Sanctuary',
  milestones: [
    JourneyMilestone(
      level: 2,
      rewardId: 'animalfun.journey.paw_trail',
      rewardName: 'Paw Trail',
    ),
    JourneyMilestone(
      level: 4,
      rewardId: 'animalfun.journey.bee_badge',
      rewardName: 'Busy Bee Badge',
    ),
    JourneyMilestone(
      level: 7,
      rewardId: 'animalfun.journey.fox_mask',
      rewardName: 'Fox Mask',
    ),
    JourneyMilestone(
      level: 10,
      rewardId: 'animalfun.journey.meadow_morning',
      rewardName: 'Meadow Morning',
    ),
    JourneyMilestone(
      level: 13,
      rewardId: 'animalfun.journey.owl_wings',
      rewardName: 'Owl Wings',
    ),
    JourneyMilestone(
      level: 16,
      rewardId: 'animalfun.journey.jungle_canopy',
      rewardName: 'Jungle Canopy',
    ),
    JourneyMilestone(
      level: 20,
      rewardId: 'animalfun.journey.tiger_stripes',
      rewardName: 'Tiger Stripes',
    ),
    JourneyMilestone(
      level: 23,
      rewardId: 'animalfun.journey.pack_banner',
      rewardName: 'Pack Banner',
    ),
    JourneyMilestone(
      level: 26,
      rewardId: 'animalfun.journey.savanna_sunset',
      rewardName: 'Savanna Sunset',
    ),
    JourneyMilestone(
      level: 30,
      rewardId: 'animalfun.journey.sanctuary_guardian',
      rewardName: 'Sanctuary Guardian',
    ),
  ],
  collection: [
    CollectionItem(
      id: 'animalfun.collection.rabbit',
      name: 'Meadow Rabbit',
      symbol: '🐇',
      unlockLevel: 1,
    ),
    CollectionItem(
      id: 'animalfun.collection.fox',
      name: 'Clever Fox',
      symbol: '🦊',
      unlockLevel: 2,
    ),
    CollectionItem(
      id: 'animalfun.collection.owl',
      name: 'Moonlit Owl',
      symbol: '🦉',
      unlockLevel: 4,
    ),
    CollectionItem(
      id: 'animalfun.collection.panda',
      name: 'Bamboo Panda',
      symbol: '🐼',
      unlockLevel: 6,
    ),
    CollectionItem(
      id: 'animalfun.collection.lion',
      name: 'Golden Lion',
      symbol: '🦁',
      unlockLevel: 8,
    ),
    CollectionItem(
      id: 'animalfun.collection.elephant',
      name: 'Gentle Elephant',
      symbol: '🐘',
      unlockLevel: 11,
    ),
    CollectionItem(
      id: 'animalfun.collection.giraffe',
      name: 'Tall Giraffe',
      symbol: '🦒',
      unlockLevel: 14,
    ),
    CollectionItem(
      id: 'animalfun.collection.tiger',
      name: 'Forest Tiger',
      symbol: '🐅',
      unlockLevel: 17,
    ),
    CollectionItem(
      id: 'animalfun.collection.dolphin',
      name: 'Silver Dolphin',
      symbol: '🐬',
      unlockLevel: 20,
    ),
    CollectionItem(
      id: 'animalfun.collection.gorilla',
      name: 'Mountain Gorilla',
      symbol: '🦍',
      unlockLevel: 23,
    ),
    CollectionItem(
      id: 'animalfun.collection.eagle',
      name: 'Sky Eagle',
      symbol: '🦅',
      unlockLevel: 26,
    ),
    CollectionItem(
      id: 'animalfun.collection.unicorn',
      name: 'Legendary Unicorn',
      symbol: '🦄',
      unlockLevel: 30,
    ),
  ],
  dailyMissions: [
    MissionTemplate(
      id: 'animalfun.daily.easy.two_patrols',
      metric: ProgressMetric.completedRuns,
      target: 2,
      xpReward: 80,
      title: 'Finish two forest patrols',
    ),
    MissionTemplate(
      id: 'animalfun.daily.skill.safe_passages',
      metric: ProgressMetric.obstacles,
      target: 30,
      xpReward: 120,
      title: 'Make 30 safe passages',
    ),
    MissionTemplate(
      id: 'animalfun.daily.signature.pack_shields',
      metric: ProgressMetric.signatureActions,
      target: 5,
      xpReward: 160,
      title: 'Activate five Pack Shields',
    ),
  ],
  weeklyMission: MissionTemplate(
    id: 'animalfun.weekly.rescue_tokens',
    metric: ProgressMetric.collectibles,
    target: 75,
    xpReward: 600,
    title: 'Gather 75 rescue tokens this week',
  ),
  achievements: [
    AchievementTemplate(
      id: 'animalfun.achievement.pack_protector',
      metric: ProgressMetric.signatureActions,
      thresholds: [25, 100, 300],
      title: 'Pack Protector',
    ),
    AchievementTemplate(
      id: 'animalfun.achievement.sanctuary_keeper',
      metric: ProgressMetric.collectibles,
      thresholds: [100, 500, 1500],
      title: 'Sanctuary Keeper',
    ),
    AchievementTemplate(
      id: 'animalfun.achievement.trailblazer',
      metric: ProgressMetric.obstacles,
      thresholds: [250, 1000, 3000],
      title: 'Wild Trailblazer',
    ),
  ],
);

const gemFunProgressionContent = FlavorProgressionContent(
  variant: GameVariant.gemFun,
  journeyName: 'Crystal Depths',
  collectionName: 'Crystal Vault',
  milestones: [
    JourneyMilestone(
      level: 2,
      rewardId: 'gemfun.journey.quartz_trail',
      rewardName: 'Quartz Trail',
    ),
    JourneyMilestone(
      level: 4,
      rewardId: 'gemfun.journey.amethyst_glow',
      rewardName: 'Amethyst Glow',
    ),
    JourneyMilestone(
      level: 7,
      rewardId: 'gemfun.journey.emerald_edge',
      rewardName: 'Emerald Edge',
    ),
    JourneyMilestone(
      level: 10,
      rewardId: 'gemfun.journey.sapphire_cavern',
      rewardName: 'Sapphire Cavern',
    ),
    JourneyMilestone(
      level: 13,
      rewardId: 'gemfun.journey.ruby_shards',
      rewardName: 'Ruby Shards',
    ),
    JourneyMilestone(
      level: 16,
      rewardId: 'gemfun.journey.opal_prism',
      rewardName: 'Opal Prism',
    ),
    JourneyMilestone(
      level: 20,
      rewardId: 'gemfun.journey.diamond_aura',
      rewardName: 'Diamond Aura',
    ),
    JourneyMilestone(
      level: 23,
      rewardId: 'gemfun.journey.royal_vault',
      rewardName: 'Royal Vault',
    ),
    JourneyMilestone(
      level: 26,
      rewardId: 'gemfun.journey.aurora_crystal',
      rewardName: 'Aurora Crystal',
    ),
    JourneyMilestone(
      level: 30,
      rewardId: 'gemfun.journey.crystal_sovereign',
      rewardName: 'Crystal Sovereign',
    ),
  ],
  collection: [
    CollectionItem(
      id: 'gemfun.collection.quartz',
      name: 'Clear Quartz',
      symbol: '◇',
      unlockLevel: 1,
    ),
    CollectionItem(
      id: 'gemfun.collection.amethyst',
      name: 'Amethyst',
      symbol: '🟣',
      unlockLevel: 2,
    ),
    CollectionItem(
      id: 'gemfun.collection.topaz',
      name: 'Golden Topaz',
      symbol: '🟡',
      unlockLevel: 4,
    ),
    CollectionItem(
      id: 'gemfun.collection.emerald',
      name: 'Emerald',
      symbol: '🟢',
      unlockLevel: 6,
    ),
    CollectionItem(
      id: 'gemfun.collection.sapphire',
      name: 'Sapphire',
      symbol: '🔵',
      unlockLevel: 8,
    ),
    CollectionItem(
      id: 'gemfun.collection.ruby',
      name: 'Ruby',
      symbol: '🔺',
      unlockLevel: 11,
    ),
    CollectionItem(
      id: 'gemfun.collection.opal',
      name: 'Rainbow Opal',
      symbol: '🩷',
      unlockLevel: 14,
    ),
    CollectionItem(
      id: 'gemfun.collection.aquamarine',
      name: 'Aquamarine',
      symbol: '💧',
      unlockLevel: 17,
    ),
    CollectionItem(
      id: 'gemfun.collection.garnet',
      name: 'Fire Garnet',
      symbol: '🔴',
      unlockLevel: 20,
    ),
    CollectionItem(
      id: 'gemfun.collection.moonstone',
      name: 'Moonstone',
      symbol: '🌙',
      unlockLevel: 23,
    ),
    CollectionItem(
      id: 'gemfun.collection.diamond',
      name: 'Blue Diamond',
      symbol: '💎',
      unlockLevel: 26,
    ),
    CollectionItem(
      id: 'gemfun.collection.crown_jewel',
      name: 'Crown Jewel',
      symbol: '👑',
      unlockLevel: 30,
    ),
  ],
  dailyMissions: [
    MissionTemplate(
      id: 'gemfun.daily.easy.two_excavations',
      metric: ProgressMetric.completedRuns,
      target: 2,
      xpReward: 80,
      title: 'Finish two excavations',
    ),
    MissionTemplate(
      id: 'gemfun.daily.skill.clear_rockfalls',
      metric: ProgressMetric.obstacles,
      target: 32,
      xpReward: 120,
      title: 'Clear 32 rockfalls',
    ),
    MissionTemplate(
      id: 'gemfun.daily.signature.forge_crowns',
      metric: ProgressMetric.signatureActions,
      target: 4,
      xpReward: 160,
      title: 'Forge four crystal crowns',
    ),
  ],
  weeklyMission: MissionTemplate(
    id: 'gemfun.weekly.fill_vault',
    metric: ProgressMetric.collectibles,
    target: 80,
    xpReward: 600,
    title: 'Store 80 gems in the vault',
  ),
  achievements: [
    AchievementTemplate(
      id: 'gemfun.achievement.crown_forger',
      metric: ProgressMetric.signatureActions,
      thresholds: [20, 80, 250],
      title: 'Crown Forger',
    ),
    AchievementTemplate(
      id: 'gemfun.achievement.vault_keeper',
      metric: ProgressMetric.collectibles,
      thresholds: [100, 500, 1500],
      title: 'Crystal Vault Keeper',
    ),
    AchievementTemplate(
      id: 'gemfun.achievement.deep_delver',
      metric: ProgressMetric.obstacles,
      thresholds: [250, 1000, 3000],
      title: 'Deep Delver',
    ),
  ],
);

const spaceFunProgressionContent = FlavorProgressionContent(
  variant: GameVariant.spaceFun,
  journeyName: 'Galaxy Expedition',
  collectionName: 'Star Atlas',
  milestones: [
    JourneyMilestone(
      level: 2,
      rewardId: 'spacefun.journey.comet_trail',
      rewardName: 'Comet Trail',
    ),
    JourneyMilestone(
      level: 4,
      rewardId: 'spacefun.journey.moon_badge',
      rewardName: 'Moon Badge',
    ),
    JourneyMilestone(
      level: 7,
      rewardId: 'spacefun.journey.mars_horizon',
      rewardName: 'Mars Horizon',
    ),
    JourneyMilestone(
      level: 10,
      rewardId: 'spacefun.journey.solar_sail',
      rewardName: 'Solar Sail',
    ),
    JourneyMilestone(
      level: 13,
      rewardId: 'spacefun.journey.saturn_rings',
      rewardName: 'Saturn Rings',
    ),
    JourneyMilestone(
      level: 16,
      rewardId: 'spacefun.journey.nebula_sky',
      rewardName: 'Nebula Sky',
    ),
    JourneyMilestone(
      level: 20,
      rewardId: 'spacefun.journey.pulsar_glow',
      rewardName: 'Pulsar Glow',
    ),
    JourneyMilestone(
      level: 23,
      rewardId: 'spacefun.journey.galactic_wings',
      rewardName: 'Galactic Wings',
    ),
    JourneyMilestone(
      level: 26,
      rewardId: 'spacefun.journey.black_hole_frame',
      rewardName: 'Black Hole Frame',
    ),
    JourneyMilestone(
      level: 30,
      rewardId: 'spacefun.journey.star_commander',
      rewardName: 'Star Commander',
    ),
  ],
  collection: [
    CollectionItem(
      id: 'spacefun.collection.moon',
      name: 'The Moon',
      symbol: '🌙',
      unlockLevel: 1,
    ),
    CollectionItem(
      id: 'spacefun.collection.mercury',
      name: 'Mercury',
      symbol: '☿',
      unlockLevel: 2,
    ),
    CollectionItem(
      id: 'spacefun.collection.venus',
      name: 'Venus',
      symbol: '♀',
      unlockLevel: 4,
    ),
    CollectionItem(
      id: 'spacefun.collection.earth',
      name: 'Earth',
      symbol: '🌍',
      unlockLevel: 6,
    ),
    CollectionItem(
      id: 'spacefun.collection.mars',
      name: 'Mars',
      symbol: '♂',
      unlockLevel: 8,
    ),
    CollectionItem(
      id: 'spacefun.collection.jupiter',
      name: 'Jupiter',
      symbol: '♃',
      unlockLevel: 11,
    ),
    CollectionItem(
      id: 'spacefun.collection.saturn',
      name: 'Saturn',
      symbol: '🪐',
      unlockLevel: 14,
    ),
    CollectionItem(
      id: 'spacefun.collection.uranus',
      name: 'Uranus',
      symbol: '⛢',
      unlockLevel: 17,
    ),
    CollectionItem(
      id: 'spacefun.collection.neptune',
      name: 'Neptune',
      symbol: '♆',
      unlockLevel: 20,
    ),
    CollectionItem(
      id: 'spacefun.collection.comet',
      name: 'Silver Comet',
      symbol: '☄',
      unlockLevel: 23,
    ),
    CollectionItem(
      id: 'spacefun.collection.nebula',
      name: 'Orion Nebula',
      symbol: '🌌',
      unlockLevel: 26,
    ),
    CollectionItem(
      id: 'spacefun.collection.black_hole',
      name: 'Black Hole',
      symbol: '🕳',
      unlockLevel: 30,
    ),
  ],
  dailyMissions: [
    MissionTemplate(
      id: 'spacefun.daily.easy.two_launches',
      metric: ProgressMetric.completedRuns,
      target: 2,
      xpReward: 80,
      title: 'Complete two launches',
    ),
    MissionTemplate(
      id: 'spacefun.daily.skill.dodge_asteroids',
      metric: ProgressMetric.obstacles,
      target: 35,
      xpReward: 120,
      title: 'Navigate past 35 asteroids',
    ),
    MissionTemplate(
      id: 'spacefun.daily.signature.complete_orbits',
      metric: ProgressMetric.signatureActions,
      target: 5,
      xpReward: 160,
      title: 'Complete five perfect orbits',
    ),
  ],
  weeklyMission: MissionTemplate(
    id: 'spacefun.weekly.harvest_energy',
    metric: ProgressMetric.collectibles,
    target: 90,
    xpReward: 600,
    title: 'Harvest 90 energy cells this week',
  ),
  achievements: [
    AchievementTemplate(
      id: 'spacefun.achievement.orbit_ace',
      metric: ProgressMetric.signatureActions,
      thresholds: [25, 100, 300],
      title: 'Orbit Ace',
    ),
    AchievementTemplate(
      id: 'spacefun.achievement.energy_harvester',
      metric: ProgressMetric.collectibles,
      thresholds: [100, 500, 1500],
      title: 'Energy Harvester',
    ),
    AchievementTemplate(
      id: 'spacefun.achievement.asteroid_navigator',
      metric: ProgressMetric.obstacles,
      thresholds: [250, 1000, 3000],
      title: 'Asteroid Navigator',
    ),
  ],
);

/// Progression content for the four extended-theme flavors.
const Map<GameVariant, FlavorProgressionContent>
extendedFlavorProgressionContents = {
  GameVariant.candyFun: candyFunProgressionContent,
  GameVariant.animalFun: animalFunProgressionContent,
  GameVariant.gemFun: gemFunProgressionContent,
  GameVariant.spaceFun: spaceFunProgressionContent,
};

FlavorProgressionContent? extendedProgressionContentFor(GameVariant variant) =>
    extendedFlavorProgressionContents[variant];
