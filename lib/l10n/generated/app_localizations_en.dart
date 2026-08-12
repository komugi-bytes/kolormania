// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Colorfun';

  @override
  String get progress => 'Progress';

  @override
  String get journey => 'JOURNEY';

  @override
  String get collection => 'COLLECTION';

  @override
  String discoveryNumber(int number) {
    return 'Discovery $number';
  }

  @override
  String levelReward(int level) {
    return 'Level $level badge';
  }

  @override
  String get missions => 'MISSIONS';

  @override
  String get achievements => 'ACHIEVEMENTS';

  @override
  String get chooseMode => 'CHOOSE A MODE';

  @override
  String get classicMode => 'Classic';

  @override
  String get sprintMode => 'Sprint';

  @override
  String get precisionMode => 'Precision';

  @override
  String get zenMode => 'Zen';

  @override
  String get oneLifeMode => 'One Life';

  @override
  String get classicModeDescription => 'The original endless climb';

  @override
  String get sprintModeDescription => 'Score as much as possible in 60 seconds';

  @override
  String get precisionModeDescription => 'Only clean pickup passes score';

  @override
  String get zenModeDescription => 'Three mistakes are forgiven';

  @override
  String get oneLifeModeDescription => 'No revive; every jump counts';

  @override
  String levelLabel(int level) {
    return 'LEVEL $level';
  }

  @override
  String xpProgress(int current, int target) {
    return '$current/$target XP';
  }

  @override
  String collectionProgress(int unlocked, int total) {
    return '$unlocked/$total DISCOVERED';
  }

  @override
  String get dailyMissions => 'DAILY MISSIONS';

  @override
  String get weeklyMission => 'WEEKLY CHALLENGE';

  @override
  String missionProgress(int current, int target) {
    return '$current/$target';
  }

  @override
  String get completed => 'COMPLETED';

  @override
  String get locked => 'LOCKED';

  @override
  String unlockAtLevel(int level) {
    return 'Unlocks at level $level';
  }

  @override
  String nextReward(String reward) {
    return 'NEXT: $reward';
  }

  @override
  String runXpEarned(int xp) {
    return '+$xp XP THIS RUN';
  }

  @override
  String ghostTarget(int score) {
    return 'PERSONAL GHOST $score';
  }

  @override
  String get newDiscovery => 'NEW DISCOVERY';

  @override
  String get viewProgress => 'VIEW PROGRESS';

  @override
  String missionScoreGoal(int target) {
    return 'Earn $target points';
  }

  @override
  String missionObstacleGoal(int target) {
    return 'Clear $target obstacles';
  }

  @override
  String missionCollectibleGoal(int target) {
    return 'Collect $target items';
  }

  @override
  String missionSignatureGoal(int target) {
    return 'Complete $target signature actions';
  }

  @override
  String missionRunGoal(int target) {
    return 'Complete $target runs';
  }

  @override
  String get play => 'PLAY';

  @override
  String get shop => 'Shop';

  @override
  String get howToPlay => 'HOW TO PLAY';

  @override
  String get howToPlayAction => 'How to play';

  @override
  String get settings => 'SETTINGS';

  @override
  String get settingsAction => 'Settings';

  @override
  String get backToMenu => 'Back to menu';

  @override
  String get tapPlayToBegin => 'TAP PLAY TO BEGIN';

  @override
  String get best => 'BEST';

  @override
  String get pause => 'Pause';

  @override
  String get tapToStart => 'TAP TO START';

  @override
  String get paused => 'PAUSED';

  @override
  String get resume => 'RESUME';

  @override
  String get restart => 'RESTART';

  @override
  String get menu => 'MENU';

  @override
  String get music => 'Music';

  @override
  String get soundEffects => 'Sound effects';

  @override
  String get revive => 'REVIVE';

  @override
  String get retry => 'RETRY';

  @override
  String get newBest => 'NEW BEST';

  @override
  String get score => 'SCORE';

  @override
  String bestScore(int score) {
    return 'BEST $score';
  }

  @override
  String starsThisRun(int count) {
    return '+$count this run';
  }

  @override
  String get tutorialJumpTitle => 'TAP TO JUMP';

  @override
  String get tutorialJumpBody => 'Gravity never stops. Neither should you.';

  @override
  String get tutorialMatchTitle => 'MATCH THE COLOUR';

  @override
  String get tutorialMatchBody => 'You can only pass through the section that matches your ball.';

  @override
  String get fruitTutorialMatchTitle => 'MATCH THE FRUIT';

  @override
  String get fruitTutorialMatchBody => 'You can only pass through the section marked with your fruit.';

  @override
  String get shapeTutorialMatchTitle => 'MATCH THE SHAPE';

  @override
  String get shapeTutorialMatchBody => 'You can only pass through the section marked with your shape.';

  @override
  String get candyTutorialMatchTitle => 'MATCH THE CANDY';

  @override
  String get candyTutorialMatchBody => 'You can only pass through the section marked with your candy.';

  @override
  String get animalTutorialMatchTitle => 'MATCH THE ANIMAL';

  @override
  String get animalTutorialMatchBody => 'You can only pass through the section marked with your animal.';

  @override
  String get gemTutorialMatchTitle => 'MATCH THE GEM';

  @override
  String get gemTutorialMatchBody => 'You can only pass through the section marked with your gem.';

  @override
  String get spaceTutorialMatchTitle => 'MATCH THE SPACE SYMBOL';

  @override
  String get spaceTutorialMatchBody => 'You can only pass through the section marked with your space symbol.';

  @override
  String get tutorialSwitcherTitle => 'TAKE THE SWITCHER';

  @override
  String get tutorialSwitcherBody => 'The multicoloured disc changes what colour you are.';

  @override
  String get fruitTutorialSwitcherTitle => 'TAKE THE FRUIT MIXER';

  @override
  String get fruitTutorialSwitcherBody => 'The fruit wheel changes which fruit you are.';

  @override
  String get shapeTutorialSwitcherTitle => 'TAKE THE SHAPE MIXER';

  @override
  String get shapeTutorialSwitcherBody => 'The shape wheel changes which shape you are.';

  @override
  String get candyTutorialSwitcherTitle => 'TAKE THE CANDY MIXER';

  @override
  String get candyTutorialSwitcherBody => 'The candy wheel changes which candy you are.';

  @override
  String get animalTutorialSwitcherTitle => 'TAKE THE ANIMAL MIXER';

  @override
  String get animalTutorialSwitcherBody => 'The animal wheel changes which animal you are.';

  @override
  String get gemTutorialSwitcherTitle => 'TAKE THE GEM MIXER';

  @override
  String get gemTutorialSwitcherBody => 'The gem wheel changes which gem you are.';

  @override
  String get spaceTutorialSwitcherTitle => 'TAKE THE SPACE MIXER';

  @override
  String get spaceTutorialSwitcherBody => 'The space wheel changes which symbol you are.';

  @override
  String get next => 'NEXT';

  @override
  String get skins => 'SKINS';

  @override
  String get equipped => 'EQUIPPED';

  @override
  String get tapToWear => 'TAP TO WEAR';

  @override
  String get haptics => 'Haptics';

  @override
  String get hapticsDescription => 'Vibrate on jumps and pickups';

  @override
  String get colorSymbols => 'Colour symbols';

  @override
  String get colorSymbolsDescription => 'Add shapes to colours for easier matching';

  @override
  String get dailyChallenge => 'DAILY CHALLENGE';

  @override
  String get menuTaglineColor => 'CHAIN PERFECT PASSES';

  @override
  String get menuTaglineFruit => 'COMPLETE THE HARVEST';

  @override
  String get menuTaglineShape => 'MASTER THE APEX';

  @override
  String get menuTaglineCandy => 'ACTIVATE THE SUGAR RUSH';

  @override
  String get menuTaglineAnimal => 'CHARGE THE PACK SHIELD';

  @override
  String get menuTaglineGem => 'FORGE THE CRYSTAL CROWN';

  @override
  String get menuTaglineSpace => 'TIME YOUR GRAVITY ASSISTS';

  @override
  String get dailyChallengeBadge => 'TODAY\'S COURSE';

  @override
  String dailyChallengeGoal(int target) {
    return 'TODAY · TARGET $target';
  }

  @override
  String perfectCombo(int multiplier, int combo) {
    return 'PERFECT ×$multiplier · $combo';
  }

  @override
  String get obstaclesClearedLabel => 'CLEARED';

  @override
  String get perfectPassesLabel => 'PERFECT';

  @override
  String get maxComboLabel => 'BEST CHAIN';

  @override
  String dailyHarvestGoal(int collected, int target) {
    return 'TODAY · $collected/$target FRUIT';
  }

  @override
  String basketsFilled(int count) {
    return 'BASKETS $count';
  }

  @override
  String get fruitsCollectedLabel => 'FRUIT';

  @override
  String get basketsFilledLabel => 'BASKETS';

  @override
  String get harvestBonusLabel => 'BONUS';

  @override
  String dailyPrecisionGoal(int precise, int target) {
    return 'TODAY · $precise/$target PRECISE';
  }

  @override
  String blueprintsBuilt(int count) {
    return 'BLUEPRINTS $count';
  }

  @override
  String get precisionPassesLabel => 'PRECISE';

  @override
  String get blueprintsLabel => 'BLUEPRINTS';

  @override
  String get bestPrecisionChainLabel => 'BEST CHAIN';

  @override
  String sugarRushActive(int remaining) {
    return 'SUGAR RUSH ×2 · $remaining';
  }

  @override
  String sugarCharge(int charge, int total) {
    return 'SUGAR $charge/$total';
  }

  @override
  String dailySugarGoal(int clears, int target) {
    return 'TODAY · $clears/$target RUSH CLEARS';
  }

  @override
  String get sugarRushesLabel => 'RUSHES';

  @override
  String get rushClearsLabel => 'RUSH CLEARS';

  @override
  String get sugarBonusLabel => 'BONUS';

  @override
  String get packShieldReady => 'PACK SHIELD READY';

  @override
  String packShieldCharge(int charge, int total) {
    return 'PACK $charge/$total';
  }

  @override
  String dailyShieldGoal(int shields, int target) {
    return 'TODAY · $shields/$target SHIELDS';
  }

  @override
  String get shieldsEarnedLabel => 'SHIELDS';

  @override
  String get packRescuesLabel => 'RESCUES';

  @override
  String get rescueBonusLabel => 'BONUS';

  @override
  String crystalForgeProgress(int chain, int total) {
    return 'FORGE $chain/$total';
  }

  @override
  String dailyCrystalGoal(int crowns, int target) {
    return 'TODAY · $crowns/$target CROWNS';
  }

  @override
  String get polishedGemsLabel => 'POLISHED';

  @override
  String get crystalCrownsLabel => 'CROWNS';

  @override
  String get crystalBonusLabel => 'BONUS';

  @override
  String orbitCadenceProgress(int cadence, int total) {
    return 'ORBIT $cadence/$total';
  }

  @override
  String dailyOrbitGoal(int orbits, int target) {
    return 'TODAY · $orbits/$target ORBITS';
  }

  @override
  String get gravityAssistsLabel => 'ASSISTS';

  @override
  String get orbitsCompletedLabel => 'ORBITS';

  @override
  String get orbitBonusLabel => 'BONUS';

  @override
  String get resetProgress => 'RESET PROGRESS';

  @override
  String get resetWarning => 'This clears your journey, missions, collection, scores, stars and skins. It cannot be undone.';

  @override
  String get cancel => 'CANCEL';

  @override
  String get erase => 'ERASE';

  @override
  String get credits => 'COLORFUN — MADE WITH FLUTTER & FLAME';

  @override
  String get fruitCredits => 'FRUIT FUN — MADE WITH FLUTTER & FLAME';

  @override
  String get shapeCredits => 'SHAPE FUN — MADE WITH FLUTTER & FLAME';

  @override
  String get candyCredits => 'CANDY FUN — MADE WITH FLUTTER & FLAME';

  @override
  String get animalCredits => 'ANIMAL FUN — MADE WITH FLUTTER & FLAME';

  @override
  String get gemCredits => 'GEM FUN — MADE WITH FLUTTER & FLAME';

  @override
  String get spaceCredits => 'SPACE FUN — MADE WITH FLUTTER & FLAME';

  @override
  String get skinClassic => 'Classic';

  @override
  String get skinEclipse => 'Eclipse';

  @override
  String get skinEmber => 'Ember';

  @override
  String get skinComet => 'Comet';

  @override
  String get skinHalo => 'Halo';

  @override
  String get skinSatellite => 'Satellite';

  @override
  String get skinVapor => 'Vapor';

  @override
  String get skinPulse => 'Pulse';

  @override
  String get skinQuasar => 'Quasar';

  @override
  String get skinSingularity => 'Singularity';

  @override
  String get skinThemeNeon => 'Neon';

  @override
  String get skinThemeOrchard => 'Orchard';

  @override
  String get skinThemePrism => 'Prism';

  @override
  String get skinThemeSugar => 'Sugar';

  @override
  String get skinThemeWild => 'Wild';

  @override
  String get skinThemeCrystal => 'Crystal';

  @override
  String get skinThemeCosmic => 'Cosmic';
}
