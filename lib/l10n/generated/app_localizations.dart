import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('pt')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Colorfun'**
  String get appTitle;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @journey.
  ///
  /// In en, this message translates to:
  /// **'JOURNEY'**
  String get journey;

  /// No description provided for @collection.
  ///
  /// In en, this message translates to:
  /// **'COLLECTION'**
  String get collection;

  /// No description provided for @discoveryNumber.
  ///
  /// In en, this message translates to:
  /// **'Discovery {number}'**
  String discoveryNumber(int number);

  /// No description provided for @levelReward.
  ///
  /// In en, this message translates to:
  /// **'Level {level} badge'**
  String levelReward(int level);

  /// No description provided for @missions.
  ///
  /// In en, this message translates to:
  /// **'MISSIONS'**
  String get missions;

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'ACHIEVEMENTS'**
  String get achievements;

  /// No description provided for @chooseMode.
  ///
  /// In en, this message translates to:
  /// **'CHOOSE A MODE'**
  String get chooseMode;

  /// No description provided for @classicMode.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get classicMode;

  /// No description provided for @sprintMode.
  ///
  /// In en, this message translates to:
  /// **'Sprint'**
  String get sprintMode;

  /// No description provided for @precisionMode.
  ///
  /// In en, this message translates to:
  /// **'Precision'**
  String get precisionMode;

  /// No description provided for @zenMode.
  ///
  /// In en, this message translates to:
  /// **'Zen'**
  String get zenMode;

  /// No description provided for @oneLifeMode.
  ///
  /// In en, this message translates to:
  /// **'One Life'**
  String get oneLifeMode;

  /// No description provided for @classicModeDescription.
  ///
  /// In en, this message translates to:
  /// **'The original endless climb'**
  String get classicModeDescription;

  /// No description provided for @sprintModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Score as much as possible in 60 seconds'**
  String get sprintModeDescription;

  /// No description provided for @precisionModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Only clean pickup passes score'**
  String get precisionModeDescription;

  /// No description provided for @zenModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Three mistakes are forgiven'**
  String get zenModeDescription;

  /// No description provided for @oneLifeModeDescription.
  ///
  /// In en, this message translates to:
  /// **'No revive; every jump counts'**
  String get oneLifeModeDescription;

  /// No description provided for @levelLabel.
  ///
  /// In en, this message translates to:
  /// **'LEVEL {level}'**
  String levelLabel(int level);

  /// No description provided for @xpProgress.
  ///
  /// In en, this message translates to:
  /// **'{current}/{target} XP'**
  String xpProgress(int current, int target);

  /// No description provided for @collectionProgress.
  ///
  /// In en, this message translates to:
  /// **'{unlocked}/{total} DISCOVERED'**
  String collectionProgress(int unlocked, int total);

  /// No description provided for @dailyMissions.
  ///
  /// In en, this message translates to:
  /// **'DAILY MISSIONS'**
  String get dailyMissions;

  /// No description provided for @weeklyMission.
  ///
  /// In en, this message translates to:
  /// **'WEEKLY CHALLENGE'**
  String get weeklyMission;

  /// No description provided for @missionProgress.
  ///
  /// In en, this message translates to:
  /// **'{current}/{target}'**
  String missionProgress(int current, int target);

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get completed;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'LOCKED'**
  String get locked;

  /// No description provided for @unlockAtLevel.
  ///
  /// In en, this message translates to:
  /// **'Unlocks at level {level}'**
  String unlockAtLevel(int level);

  /// No description provided for @nextReward.
  ///
  /// In en, this message translates to:
  /// **'NEXT: {reward}'**
  String nextReward(String reward);

  /// No description provided for @runXpEarned.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP THIS RUN'**
  String runXpEarned(int xp);

  /// No description provided for @ghostTarget.
  ///
  /// In en, this message translates to:
  /// **'PERSONAL GHOST {score}'**
  String ghostTarget(int score);

  /// No description provided for @newDiscovery.
  ///
  /// In en, this message translates to:
  /// **'NEW DISCOVERY'**
  String get newDiscovery;

  /// No description provided for @viewProgress.
  ///
  /// In en, this message translates to:
  /// **'VIEW PROGRESS'**
  String get viewProgress;

  /// No description provided for @missionScoreGoal.
  ///
  /// In en, this message translates to:
  /// **'Earn {target} points'**
  String missionScoreGoal(int target);

  /// No description provided for @missionObstacleGoal.
  ///
  /// In en, this message translates to:
  /// **'Clear {target} obstacles'**
  String missionObstacleGoal(int target);

  /// No description provided for @missionCollectibleGoal.
  ///
  /// In en, this message translates to:
  /// **'Collect {target} items'**
  String missionCollectibleGoal(int target);

  /// No description provided for @missionSignatureGoal.
  ///
  /// In en, this message translates to:
  /// **'Complete {target} signature actions'**
  String missionSignatureGoal(int target);

  /// No description provided for @missionRunGoal.
  ///
  /// In en, this message translates to:
  /// **'Complete {target} runs'**
  String missionRunGoal(int target);

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'PLAY'**
  String get play;

  /// No description provided for @shop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shop;

  /// No description provided for @howToPlay.
  ///
  /// In en, this message translates to:
  /// **'HOW TO PLAY'**
  String get howToPlay;

  /// No description provided for @howToPlayAction.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get howToPlayAction;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'SETTINGS'**
  String get settings;

  /// No description provided for @settingsAction.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsAction;

  /// No description provided for @backToMenu.
  ///
  /// In en, this message translates to:
  /// **'Back to menu'**
  String get backToMenu;

  /// No description provided for @tapPlayToBegin.
  ///
  /// In en, this message translates to:
  /// **'TAP PLAY TO BEGIN'**
  String get tapPlayToBegin;

  /// No description provided for @best.
  ///
  /// In en, this message translates to:
  /// **'BEST'**
  String get best;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @tapToStart.
  ///
  /// In en, this message translates to:
  /// **'TAP TO START'**
  String get tapToStart;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'PAUSED'**
  String get paused;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'RESUME'**
  String get resume;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'RESTART'**
  String get restart;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'MENU'**
  String get menu;

  /// No description provided for @music.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get music;

  /// No description provided for @soundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get soundEffects;

  /// No description provided for @revive.
  ///
  /// In en, this message translates to:
  /// **'REVIVE'**
  String get revive;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'RETRY'**
  String get retry;

  /// No description provided for @newBest.
  ///
  /// In en, this message translates to:
  /// **'NEW BEST'**
  String get newBest;

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'SCORE'**
  String get score;

  /// No description provided for @bestScore.
  ///
  /// In en, this message translates to:
  /// **'BEST {score}'**
  String bestScore(int score);

  /// No description provided for @starsThisRun.
  ///
  /// In en, this message translates to:
  /// **'+{count} this run'**
  String starsThisRun(int count);

  /// No description provided for @tutorialJumpTitle.
  ///
  /// In en, this message translates to:
  /// **'TAP TO JUMP'**
  String get tutorialJumpTitle;

  /// No description provided for @tutorialJumpBody.
  ///
  /// In en, this message translates to:
  /// **'Gravity never stops. Neither should you.'**
  String get tutorialJumpBody;

  /// No description provided for @tutorialMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'MATCH THE COLOUR'**
  String get tutorialMatchTitle;

  /// No description provided for @tutorialMatchBody.
  ///
  /// In en, this message translates to:
  /// **'You can only pass through the section that matches your ball.'**
  String get tutorialMatchBody;

  /// No description provided for @fruitTutorialMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'MATCH THE FRUIT'**
  String get fruitTutorialMatchTitle;

  /// No description provided for @fruitTutorialMatchBody.
  ///
  /// In en, this message translates to:
  /// **'You can only pass through the section marked with your fruit.'**
  String get fruitTutorialMatchBody;

  /// No description provided for @shapeTutorialMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'MATCH THE SHAPE'**
  String get shapeTutorialMatchTitle;

  /// No description provided for @shapeTutorialMatchBody.
  ///
  /// In en, this message translates to:
  /// **'You can only pass through the section marked with your shape.'**
  String get shapeTutorialMatchBody;

  /// No description provided for @candyTutorialMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'MATCH THE CANDY'**
  String get candyTutorialMatchTitle;

  /// No description provided for @candyTutorialMatchBody.
  ///
  /// In en, this message translates to:
  /// **'You can only pass through the section marked with your candy.'**
  String get candyTutorialMatchBody;

  /// No description provided for @animalTutorialMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'MATCH THE ANIMAL'**
  String get animalTutorialMatchTitle;

  /// No description provided for @animalTutorialMatchBody.
  ///
  /// In en, this message translates to:
  /// **'You can only pass through the section marked with your animal.'**
  String get animalTutorialMatchBody;

  /// No description provided for @gemTutorialMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'MATCH THE GEM'**
  String get gemTutorialMatchTitle;

  /// No description provided for @gemTutorialMatchBody.
  ///
  /// In en, this message translates to:
  /// **'You can only pass through the section marked with your gem.'**
  String get gemTutorialMatchBody;

  /// No description provided for @spaceTutorialMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'MATCH THE SPACE SYMBOL'**
  String get spaceTutorialMatchTitle;

  /// No description provided for @spaceTutorialMatchBody.
  ///
  /// In en, this message translates to:
  /// **'You can only pass through the section marked with your space symbol.'**
  String get spaceTutorialMatchBody;

  /// No description provided for @tutorialSwitcherTitle.
  ///
  /// In en, this message translates to:
  /// **'TAKE THE SWITCHER'**
  String get tutorialSwitcherTitle;

  /// No description provided for @tutorialSwitcherBody.
  ///
  /// In en, this message translates to:
  /// **'The multicoloured disc changes what colour you are.'**
  String get tutorialSwitcherBody;

  /// No description provided for @fruitTutorialSwitcherTitle.
  ///
  /// In en, this message translates to:
  /// **'TAKE THE FRUIT MIXER'**
  String get fruitTutorialSwitcherTitle;

  /// No description provided for @fruitTutorialSwitcherBody.
  ///
  /// In en, this message translates to:
  /// **'The fruit wheel changes which fruit you are.'**
  String get fruitTutorialSwitcherBody;

  /// No description provided for @shapeTutorialSwitcherTitle.
  ///
  /// In en, this message translates to:
  /// **'TAKE THE SHAPE MIXER'**
  String get shapeTutorialSwitcherTitle;

  /// No description provided for @shapeTutorialSwitcherBody.
  ///
  /// In en, this message translates to:
  /// **'The shape wheel changes which shape you are.'**
  String get shapeTutorialSwitcherBody;

  /// No description provided for @candyTutorialSwitcherTitle.
  ///
  /// In en, this message translates to:
  /// **'TAKE THE CANDY MIXER'**
  String get candyTutorialSwitcherTitle;

  /// No description provided for @candyTutorialSwitcherBody.
  ///
  /// In en, this message translates to:
  /// **'The candy wheel changes which candy you are.'**
  String get candyTutorialSwitcherBody;

  /// No description provided for @animalTutorialSwitcherTitle.
  ///
  /// In en, this message translates to:
  /// **'TAKE THE ANIMAL MIXER'**
  String get animalTutorialSwitcherTitle;

  /// No description provided for @animalTutorialSwitcherBody.
  ///
  /// In en, this message translates to:
  /// **'The animal wheel changes which animal you are.'**
  String get animalTutorialSwitcherBody;

  /// No description provided for @gemTutorialSwitcherTitle.
  ///
  /// In en, this message translates to:
  /// **'TAKE THE GEM MIXER'**
  String get gemTutorialSwitcherTitle;

  /// No description provided for @gemTutorialSwitcherBody.
  ///
  /// In en, this message translates to:
  /// **'The gem wheel changes which gem you are.'**
  String get gemTutorialSwitcherBody;

  /// No description provided for @spaceTutorialSwitcherTitle.
  ///
  /// In en, this message translates to:
  /// **'TAKE THE SPACE MIXER'**
  String get spaceTutorialSwitcherTitle;

  /// No description provided for @spaceTutorialSwitcherBody.
  ///
  /// In en, this message translates to:
  /// **'The space wheel changes which symbol you are.'**
  String get spaceTutorialSwitcherBody;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'NEXT'**
  String get next;

  /// No description provided for @skins.
  ///
  /// In en, this message translates to:
  /// **'SKINS'**
  String get skins;

  /// No description provided for @equipped.
  ///
  /// In en, this message translates to:
  /// **'EQUIPPED'**
  String get equipped;

  /// No description provided for @tapToWear.
  ///
  /// In en, this message translates to:
  /// **'TAP TO WEAR'**
  String get tapToWear;

  /// No description provided for @haptics.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get haptics;

  /// No description provided for @hapticsDescription.
  ///
  /// In en, this message translates to:
  /// **'Vibrate on jumps and pickups'**
  String get hapticsDescription;

  /// No description provided for @colorSymbols.
  ///
  /// In en, this message translates to:
  /// **'Colour symbols'**
  String get colorSymbols;

  /// No description provided for @colorSymbolsDescription.
  ///
  /// In en, this message translates to:
  /// **'Add shapes to colours for easier matching'**
  String get colorSymbolsDescription;

  /// No description provided for @dailyChallenge.
  ///
  /// In en, this message translates to:
  /// **'DAILY CHALLENGE'**
  String get dailyChallenge;

  /// No description provided for @menuTaglineColor.
  ///
  /// In en, this message translates to:
  /// **'CHAIN PERFECT PASSES'**
  String get menuTaglineColor;

  /// No description provided for @menuTaglineFruit.
  ///
  /// In en, this message translates to:
  /// **'COMPLETE THE HARVEST'**
  String get menuTaglineFruit;

  /// No description provided for @menuTaglineShape.
  ///
  /// In en, this message translates to:
  /// **'MASTER THE APEX'**
  String get menuTaglineShape;

  /// No description provided for @menuTaglineCandy.
  ///
  /// In en, this message translates to:
  /// **'ACTIVATE THE SUGAR RUSH'**
  String get menuTaglineCandy;

  /// No description provided for @menuTaglineAnimal.
  ///
  /// In en, this message translates to:
  /// **'CHARGE THE PACK SHIELD'**
  String get menuTaglineAnimal;

  /// No description provided for @menuTaglineGem.
  ///
  /// In en, this message translates to:
  /// **'FORGE THE CRYSTAL CROWN'**
  String get menuTaglineGem;

  /// No description provided for @menuTaglineSpace.
  ///
  /// In en, this message translates to:
  /// **'TIME YOUR GRAVITY ASSISTS'**
  String get menuTaglineSpace;

  /// No description provided for @dailyChallengeBadge.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S COURSE'**
  String get dailyChallengeBadge;

  /// No description provided for @dailyChallengeGoal.
  ///
  /// In en, this message translates to:
  /// **'TODAY · TARGET {target}'**
  String dailyChallengeGoal(int target);

  /// No description provided for @perfectCombo.
  ///
  /// In en, this message translates to:
  /// **'PERFECT ×{multiplier} · {combo}'**
  String perfectCombo(int multiplier, int combo);

  /// No description provided for @obstaclesClearedLabel.
  ///
  /// In en, this message translates to:
  /// **'CLEARED'**
  String get obstaclesClearedLabel;

  /// No description provided for @perfectPassesLabel.
  ///
  /// In en, this message translates to:
  /// **'PERFECT'**
  String get perfectPassesLabel;

  /// No description provided for @maxComboLabel.
  ///
  /// In en, this message translates to:
  /// **'BEST CHAIN'**
  String get maxComboLabel;

  /// No description provided for @dailyHarvestGoal.
  ///
  /// In en, this message translates to:
  /// **'TODAY · {collected}/{target} FRUIT'**
  String dailyHarvestGoal(int collected, int target);

  /// No description provided for @basketsFilled.
  ///
  /// In en, this message translates to:
  /// **'BASKETS {count}'**
  String basketsFilled(int count);

  /// No description provided for @fruitsCollectedLabel.
  ///
  /// In en, this message translates to:
  /// **'FRUIT'**
  String get fruitsCollectedLabel;

  /// No description provided for @basketsFilledLabel.
  ///
  /// In en, this message translates to:
  /// **'BASKETS'**
  String get basketsFilledLabel;

  /// No description provided for @harvestBonusLabel.
  ///
  /// In en, this message translates to:
  /// **'BONUS'**
  String get harvestBonusLabel;

  /// No description provided for @dailyPrecisionGoal.
  ///
  /// In en, this message translates to:
  /// **'TODAY · {precise}/{target} PRECISE'**
  String dailyPrecisionGoal(int precise, int target);

  /// No description provided for @blueprintsBuilt.
  ///
  /// In en, this message translates to:
  /// **'BLUEPRINTS {count}'**
  String blueprintsBuilt(int count);

  /// No description provided for @precisionPassesLabel.
  ///
  /// In en, this message translates to:
  /// **'PRECISE'**
  String get precisionPassesLabel;

  /// No description provided for @blueprintsLabel.
  ///
  /// In en, this message translates to:
  /// **'BLUEPRINTS'**
  String get blueprintsLabel;

  /// No description provided for @bestPrecisionChainLabel.
  ///
  /// In en, this message translates to:
  /// **'BEST CHAIN'**
  String get bestPrecisionChainLabel;

  /// No description provided for @sugarRushActive.
  ///
  /// In en, this message translates to:
  /// **'SUGAR RUSH ×2 · {remaining}'**
  String sugarRushActive(int remaining);

  /// No description provided for @sugarCharge.
  ///
  /// In en, this message translates to:
  /// **'SUGAR {charge}/{total}'**
  String sugarCharge(int charge, int total);

  /// No description provided for @dailySugarGoal.
  ///
  /// In en, this message translates to:
  /// **'TODAY · {clears}/{target} RUSH CLEARS'**
  String dailySugarGoal(int clears, int target);

  /// No description provided for @sugarRushesLabel.
  ///
  /// In en, this message translates to:
  /// **'RUSHES'**
  String get sugarRushesLabel;

  /// No description provided for @rushClearsLabel.
  ///
  /// In en, this message translates to:
  /// **'RUSH CLEARS'**
  String get rushClearsLabel;

  /// No description provided for @sugarBonusLabel.
  ///
  /// In en, this message translates to:
  /// **'BONUS'**
  String get sugarBonusLabel;

  /// No description provided for @packShieldReady.
  ///
  /// In en, this message translates to:
  /// **'PACK SHIELD READY'**
  String get packShieldReady;

  /// No description provided for @packShieldCharge.
  ///
  /// In en, this message translates to:
  /// **'PACK {charge}/{total}'**
  String packShieldCharge(int charge, int total);

  /// No description provided for @dailyShieldGoal.
  ///
  /// In en, this message translates to:
  /// **'TODAY · {shields}/{target} SHIELDS'**
  String dailyShieldGoal(int shields, int target);

  /// No description provided for @shieldsEarnedLabel.
  ///
  /// In en, this message translates to:
  /// **'SHIELDS'**
  String get shieldsEarnedLabel;

  /// No description provided for @packRescuesLabel.
  ///
  /// In en, this message translates to:
  /// **'RESCUES'**
  String get packRescuesLabel;

  /// No description provided for @rescueBonusLabel.
  ///
  /// In en, this message translates to:
  /// **'BONUS'**
  String get rescueBonusLabel;

  /// No description provided for @crystalForgeProgress.
  ///
  /// In en, this message translates to:
  /// **'FORGE {chain}/{total}'**
  String crystalForgeProgress(int chain, int total);

  /// No description provided for @dailyCrystalGoal.
  ///
  /// In en, this message translates to:
  /// **'TODAY · {crowns}/{target} CROWNS'**
  String dailyCrystalGoal(int crowns, int target);

  /// No description provided for @polishedGemsLabel.
  ///
  /// In en, this message translates to:
  /// **'POLISHED'**
  String get polishedGemsLabel;

  /// No description provided for @crystalCrownsLabel.
  ///
  /// In en, this message translates to:
  /// **'CROWNS'**
  String get crystalCrownsLabel;

  /// No description provided for @crystalBonusLabel.
  ///
  /// In en, this message translates to:
  /// **'BONUS'**
  String get crystalBonusLabel;

  /// No description provided for @orbitCadenceProgress.
  ///
  /// In en, this message translates to:
  /// **'ORBIT {cadence}/{total}'**
  String orbitCadenceProgress(int cadence, int total);

  /// No description provided for @dailyOrbitGoal.
  ///
  /// In en, this message translates to:
  /// **'TODAY · {orbits}/{target} ORBITS'**
  String dailyOrbitGoal(int orbits, int target);

  /// No description provided for @gravityAssistsLabel.
  ///
  /// In en, this message translates to:
  /// **'ASSISTS'**
  String get gravityAssistsLabel;

  /// No description provided for @orbitsCompletedLabel.
  ///
  /// In en, this message translates to:
  /// **'ORBITS'**
  String get orbitsCompletedLabel;

  /// No description provided for @orbitBonusLabel.
  ///
  /// In en, this message translates to:
  /// **'BONUS'**
  String get orbitBonusLabel;

  /// No description provided for @resetProgress.
  ///
  /// In en, this message translates to:
  /// **'RESET PROGRESS'**
  String get resetProgress;

  /// No description provided for @resetWarning.
  ///
  /// In en, this message translates to:
  /// **'This clears your journey, missions, collection, scores, stars and skins. It cannot be undone.'**
  String get resetWarning;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'CANCEL'**
  String get cancel;

  /// No description provided for @erase.
  ///
  /// In en, this message translates to:
  /// **'ERASE'**
  String get erase;

  /// No description provided for @credits.
  ///
  /// In en, this message translates to:
  /// **'COLORFUN — MADE WITH FLUTTER & FLAME'**
  String get credits;

  /// No description provided for @fruitCredits.
  ///
  /// In en, this message translates to:
  /// **'FRUIT FUN — MADE WITH FLUTTER & FLAME'**
  String get fruitCredits;

  /// No description provided for @shapeCredits.
  ///
  /// In en, this message translates to:
  /// **'SHAPE FUN — MADE WITH FLUTTER & FLAME'**
  String get shapeCredits;

  /// No description provided for @candyCredits.
  ///
  /// In en, this message translates to:
  /// **'CANDY FUN — MADE WITH FLUTTER & FLAME'**
  String get candyCredits;

  /// No description provided for @animalCredits.
  ///
  /// In en, this message translates to:
  /// **'ANIMAL FUN — MADE WITH FLUTTER & FLAME'**
  String get animalCredits;

  /// No description provided for @gemCredits.
  ///
  /// In en, this message translates to:
  /// **'GEM FUN — MADE WITH FLUTTER & FLAME'**
  String get gemCredits;

  /// No description provided for @spaceCredits.
  ///
  /// In en, this message translates to:
  /// **'SPACE FUN — MADE WITH FLUTTER & FLAME'**
  String get spaceCredits;

  /// No description provided for @skinClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get skinClassic;

  /// No description provided for @skinEclipse.
  ///
  /// In en, this message translates to:
  /// **'Eclipse'**
  String get skinEclipse;

  /// No description provided for @skinEmber.
  ///
  /// In en, this message translates to:
  /// **'Ember'**
  String get skinEmber;

  /// No description provided for @skinComet.
  ///
  /// In en, this message translates to:
  /// **'Comet'**
  String get skinComet;

  /// No description provided for @skinHalo.
  ///
  /// In en, this message translates to:
  /// **'Halo'**
  String get skinHalo;

  /// No description provided for @skinSatellite.
  ///
  /// In en, this message translates to:
  /// **'Satellite'**
  String get skinSatellite;

  /// No description provided for @skinVapor.
  ///
  /// In en, this message translates to:
  /// **'Vapor'**
  String get skinVapor;

  /// No description provided for @skinPulse.
  ///
  /// In en, this message translates to:
  /// **'Pulse'**
  String get skinPulse;

  /// No description provided for @skinQuasar.
  ///
  /// In en, this message translates to:
  /// **'Quasar'**
  String get skinQuasar;

  /// No description provided for @skinSingularity.
  ///
  /// In en, this message translates to:
  /// **'Singularity'**
  String get skinSingularity;

  /// No description provided for @skinThemeNeon.
  ///
  /// In en, this message translates to:
  /// **'Neon'**
  String get skinThemeNeon;

  /// No description provided for @skinThemeOrchard.
  ///
  /// In en, this message translates to:
  /// **'Orchard'**
  String get skinThemeOrchard;

  /// No description provided for @skinThemePrism.
  ///
  /// In en, this message translates to:
  /// **'Prism'**
  String get skinThemePrism;

  /// No description provided for @skinThemeSugar.
  ///
  /// In en, this message translates to:
  /// **'Sugar'**
  String get skinThemeSugar;

  /// No description provided for @skinThemeWild.
  ///
  /// In en, this message translates to:
  /// **'Wild'**
  String get skinThemeWild;

  /// No description provided for @skinThemeCrystal.
  ///
  /// In en, this message translates to:
  /// **'Crystal'**
  String get skinThemeCrystal;

  /// No description provided for @skinThemeCosmic.
  ///
  /// In en, this message translates to:
  /// **'Cosmic'**
  String get skinThemeCosmic;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['de', 'en', 'es', 'fr', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de': return AppLocalizationsDe();
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
    case 'fr': return AppLocalizationsFr();
    case 'pt': return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
