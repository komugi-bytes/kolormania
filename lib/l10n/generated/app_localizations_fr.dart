// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Colorfun';

  @override
  String get progress => 'Progression';

  @override
  String get journey => 'PARCOURS';

  @override
  String get collection => 'COLLECTION';

  @override
  String discoveryNumber(int number) {
    return 'Découverte $number';
  }

  @override
  String levelReward(int level) {
    return 'Badge de niveau $level';
  }

  @override
  String get missions => 'MISSIONS';

  @override
  String get achievements => 'SUCCÈS';

  @override
  String get chooseMode => 'CHOISIR UN MODE';

  @override
  String get classicMode => 'Classique';

  @override
  String get sprintMode => 'Sprint';

  @override
  String get precisionMode => 'Précision';

  @override
  String get zenMode => 'Zen';

  @override
  String get oneLifeMode => 'Une vie';

  @override
  String get classicModeDescription => 'L\'ascension infinie originale';

  @override
  String get sprintModeDescription => 'Marquez un maximum en 60 secondes';

  @override
  String get precisionModeDescription => 'Seuls les passages nets comptent';

  @override
  String get zenModeDescription => 'Trois erreurs sont pardonnées';

  @override
  String get oneLifeModeDescription => 'Sans résurrection; chaque saut compte';

  @override
  String levelLabel(int level) {
    return 'NIVEAU $level';
  }

  @override
  String xpProgress(int current, int target) {
    return '$current/$target XP';
  }

  @override
  String collectionProgress(int unlocked, int total) {
    return '$unlocked/$total DÉCOUVERTS';
  }

  @override
  String get dailyMissions => 'MISSIONS DU JOUR';

  @override
  String get weeklyMission => 'DÉFI HEBDOMADAIRE';

  @override
  String missionProgress(int current, int target) {
    return '$current/$target';
  }

  @override
  String get completed => 'TERMINÉ';

  @override
  String get locked => 'VERROUILLÉ';

  @override
  String unlockAtLevel(int level) {
    return 'Débloqué au niveau $level';
  }

  @override
  String nextReward(String reward) {
    return 'SUIVANT : $reward';
  }

  @override
  String runXpEarned(int xp) {
    return '+$xp XP CETTE PARTIE';
  }

  @override
  String ghostTarget(int score) {
    return 'FANTÔME PERSONNEL $score';
  }

  @override
  String get newDiscovery => 'NOUVELLE DÉCOUVERTE';

  @override
  String get viewProgress => 'VOIR LA PROGRESSION';

  @override
  String missionScoreGoal(int target) {
    return 'Gagner $target points';
  }

  @override
  String missionObstacleGoal(int target) {
    return 'Franchir $target obstacles';
  }

  @override
  String missionCollectibleGoal(int target) {
    return 'Collecter $target objets';
  }

  @override
  String missionSignatureGoal(int target) {
    return 'Réussir $target actions spéciales';
  }

  @override
  String missionRunGoal(int target) {
    return 'Terminer $target parties';
  }

  @override
  String get play => 'JOUER';

  @override
  String get shop => 'Boutique';

  @override
  String get howToPlay => 'COMMENT JOUER';

  @override
  String get howToPlayAction => 'Comment jouer';

  @override
  String get settings => 'PARAMÈTRES';

  @override
  String get settingsAction => 'Paramètres';

  @override
  String get backToMenu => 'Retour au menu';

  @override
  String get tapPlayToBegin => 'APPUYEZ SUR JOUER';

  @override
  String get best => 'RECORD';

  @override
  String get pause => 'Pause';

  @override
  String get tapToStart => 'TOUCHEZ POUR COMMENCER';

  @override
  String get paused => 'EN PAUSE';

  @override
  String get resume => 'REPRENDRE';

  @override
  String get restart => 'RECOMMENCER';

  @override
  String get menu => 'MENU';

  @override
  String get music => 'Musique';

  @override
  String get soundEffects => 'Effets sonores';

  @override
  String get revive => 'REVIVRE';

  @override
  String get retry => 'RÉESSAYER';

  @override
  String get newBest => 'NOUVEAU RECORD';

  @override
  String get score => 'SCORE';

  @override
  String bestScore(int score) {
    return 'RECORD $score';
  }

  @override
  String starsThisRun(int count) {
    return '+$count cette partie';
  }

  @override
  String get tutorialJumpTitle => 'TOUCHEZ POUR SAUTER';

  @override
  String get tutorialJumpBody => 'La gravité ne s’arrête jamais. Vous non plus.';

  @override
  String get tutorialMatchTitle => 'SUIVEZ LA COULEUR';

  @override
  String get tutorialMatchBody => 'Traversez uniquement la section de la même couleur que votre balle.';

  @override
  String get fruitTutorialMatchTitle => 'SUIVEZ LE FRUIT';

  @override
  String get fruitTutorialMatchBody => 'Traversez uniquement la section marquée avec votre fruit.';

  @override
  String get shapeTutorialMatchTitle => 'SUIVEZ LA FORME';

  @override
  String get shapeTutorialMatchBody => 'Traversez uniquement la section marquée avec votre forme.';

  @override
  String get candyTutorialMatchTitle => 'SUIVEZ LE BONBON';

  @override
  String get candyTutorialMatchBody => 'Traversez uniquement la section marquée avec votre bonbon.';

  @override
  String get animalTutorialMatchTitle => 'SUIVEZ L’ANIMAL';

  @override
  String get animalTutorialMatchBody => 'Traversez uniquement la section marquée avec votre animal.';

  @override
  String get gemTutorialMatchTitle => 'SUIVEZ LA GEMME';

  @override
  String get gemTutorialMatchBody => 'Traversez uniquement la section marquée avec votre gemme.';

  @override
  String get spaceTutorialMatchTitle => 'SUIVEZ LE SYMBOLE SPATIAL';

  @override
  String get spaceTutorialMatchBody => 'Traversez uniquement la section marquée avec votre symbole spatial.';

  @override
  String get tutorialSwitcherTitle => 'PRENEZ LE CHANGEUR';

  @override
  String get tutorialSwitcherBody => 'Le disque multicolore change la couleur de votre balle.';

  @override
  String get fruitTutorialSwitcherTitle => 'PRENEZ LE MÉLANGEUR';

  @override
  String get fruitTutorialSwitcherBody => 'La roue de fruits change le fruit que vous incarnez.';

  @override
  String get shapeTutorialSwitcherTitle => 'PRENEZ LE MÉLANGEUR';

  @override
  String get shapeTutorialSwitcherBody => 'La roue de formes change la forme que vous incarnez.';

  @override
  String get candyTutorialSwitcherTitle => 'PRENEZ LE MÉLANGEUR';

  @override
  String get candyTutorialSwitcherBody => 'La roue de bonbons change le bonbon que vous incarnez.';

  @override
  String get animalTutorialSwitcherTitle => 'PRENEZ LE MÉLANGEUR';

  @override
  String get animalTutorialSwitcherBody => 'La roue d’animaux change l’animal que vous incarnez.';

  @override
  String get gemTutorialSwitcherTitle => 'PRENEZ LE MÉLANGEUR';

  @override
  String get gemTutorialSwitcherBody => 'La roue de gemmes change la gemme que vous incarnez.';

  @override
  String get spaceTutorialSwitcherTitle => 'PRENEZ LE MÉLANGEUR';

  @override
  String get spaceTutorialSwitcherBody => 'La roue spatiale change le symbole que vous incarnez.';

  @override
  String get next => 'SUIVANT';

  @override
  String get skins => 'APPARENCES';

  @override
  String get equipped => 'ÉQUIPÉ';

  @override
  String get tapToWear => 'TOUCHEZ POUR ÉQUIPER';

  @override
  String get haptics => 'Vibrations';

  @override
  String get hapticsDescription => 'Vibrer lors des sauts et bonus';

  @override
  String get colorSymbols => 'Symboles de couleur';

  @override
  String get colorSymbolsDescription => 'Ajoute des formes aux couleurs pour les distinguer';

  @override
  String get dailyChallenge => 'DÉFI DU JOUR';

  @override
  String get menuTaglineColor => 'ENCHAÎNEZ LES PASSAGES PARFAITS';

  @override
  String get menuTaglineFruit => 'COMPLÉTEZ LA RÉCOLTE';

  @override
  String get menuTaglineShape => 'MAÎTRISEZ L’APOGÉE';

  @override
  String get menuTaglineCandy => 'ACTIVEZ LA RUÉE SUCRÉE';

  @override
  String get menuTaglineAnimal => 'CHARGEZ LE BOUCLIER DE MEUTE';

  @override
  String get menuTaglineGem => 'FORGEZ LA COURONNE DE CRISTAL';

  @override
  String get menuTaglineSpace => 'SYNCHRONISEZ VOS ASSISTANCES';

  @override
  String get dailyChallengeBadge => 'PARCOURS DU JOUR';

  @override
  String dailyChallengeGoal(int target) {
    return 'AUJOURD\'HUI · OBJECTIF $target';
  }

  @override
  String perfectCombo(int multiplier, int combo) {
    return 'PARFAIT ×$multiplier · $combo';
  }

  @override
  String get obstaclesClearedLabel => 'FRANCHIS';

  @override
  String get perfectPassesLabel => 'PARFAITS';

  @override
  String get maxComboLabel => 'MEILLEURE SÉRIE';

  @override
  String dailyHarvestGoal(int collected, int target) {
    return 'AUJOURD\'HUI · $collected/$target FRUITS';
  }

  @override
  String basketsFilled(int count) {
    return 'PANIERS $count';
  }

  @override
  String get fruitsCollectedLabel => 'FRUITS';

  @override
  String get basketsFilledLabel => 'PANIERS';

  @override
  String get harvestBonusLabel => 'BONUS';

  @override
  String dailyPrecisionGoal(int precise, int target) {
    return 'AUJOURD\'HUI · $precise/$target PRÉCIS';
  }

  @override
  String blueprintsBuilt(int count) {
    return 'PLANS $count';
  }

  @override
  String get precisionPassesLabel => 'PRÉCIS';

  @override
  String get blueprintsLabel => 'PLANS';

  @override
  String get bestPrecisionChainLabel => 'MEILLEURE SÉRIE';

  @override
  String sugarRushActive(int remaining) {
    return 'RUÉE SUCRÉE ×2 · $remaining';
  }

  @override
  String sugarCharge(int charge, int total) {
    return 'SUCRE $charge/$total';
  }

  @override
  String dailySugarGoal(int clears, int target) {
    return 'AUJOURD\'HUI · $clears/$target EN RUÉE';
  }

  @override
  String get sugarRushesLabel => 'RUÉES';

  @override
  String get rushClearsLabel => 'EN RUÉE';

  @override
  String get sugarBonusLabel => 'BONUS';

  @override
  String get packShieldReady => 'BOUCLIER DE MEUTE PRÊT';

  @override
  String packShieldCharge(int charge, int total) {
    return 'MEUTE $charge/$total';
  }

  @override
  String dailyShieldGoal(int shields, int target) {
    return 'AUJOURD\'HUI · $shields/$target BOUCLIERS';
  }

  @override
  String get shieldsEarnedLabel => 'BOUCLIERS';

  @override
  String get packRescuesLabel => 'SAUVETAGES';

  @override
  String get rescueBonusLabel => 'BONUS';

  @override
  String crystalForgeProgress(int chain, int total) {
    return 'FORGE $chain/$total';
  }

  @override
  String dailyCrystalGoal(int crowns, int target) {
    return 'AUJOURD’HUI · $crowns/$target COURONNES';
  }

  @override
  String get polishedGemsLabel => 'POLIES';

  @override
  String get crystalCrownsLabel => 'COURONNES';

  @override
  String get crystalBonusLabel => 'BONUS';

  @override
  String orbitCadenceProgress(int cadence, int total) {
    return 'ORBITE $cadence/$total';
  }

  @override
  String dailyOrbitGoal(int orbits, int target) {
    return 'AUJOURD’HUI · $orbits/$target ORBITES';
  }

  @override
  String get gravityAssistsLabel => 'ASSISTANCES';

  @override
  String get orbitsCompletedLabel => 'ORBITES';

  @override
  String get orbitBonusLabel => 'BONUS';

  @override
  String get resetProgress => 'RÉINITIALISER';

  @override
  String get resetWarning => 'Cela efface votre parcours, missions, collection, scores, étoiles et apparences. Cette action est irréversible.';

  @override
  String get cancel => 'ANNULER';

  @override
  String get erase => 'EFFACER';

  @override
  String get credits => 'COLORFUN — CRÉÉ AVEC FLUTTER & FLAME';

  @override
  String get fruitCredits => 'FRUIT FUN — CRÉÉ AVEC FLUTTER & FLAME';

  @override
  String get shapeCredits => 'SHAPE FUN — CRÉÉ AVEC FLUTTER & FLAME';

  @override
  String get candyCredits => 'CANDY FUN — CRÉÉ AVEC FLUTTER & FLAME';

  @override
  String get animalCredits => 'ANIMAL FUN — CRÉÉ AVEC FLUTTER & FLAME';

  @override
  String get gemCredits => 'GEM FUN — CRÉÉ AVEC FLUTTER & FLAME';

  @override
  String get spaceCredits => 'SPACE FUN — CRÉÉ AVEC FLUTTER & FLAME';

  @override
  String get skinClassic => 'Classique';

  @override
  String get skinEclipse => 'Éclipse';

  @override
  String get skinEmber => 'Braise';

  @override
  String get skinComet => 'Comète';

  @override
  String get skinHalo => 'Halo';

  @override
  String get skinSatellite => 'Satellite';

  @override
  String get skinVapor => 'Vapeur';

  @override
  String get skinPulse => 'Pulsation';

  @override
  String get skinQuasar => 'Quasar';

  @override
  String get skinSingularity => 'Singularité';

  @override
  String get skinThemeNeon => 'Néon';

  @override
  String get skinThemeOrchard => 'Verger';

  @override
  String get skinThemePrism => 'Prisme';

  @override
  String get skinThemeSugar => 'Sucre';

  @override
  String get skinThemeWild => 'Sauvage';

  @override
  String get skinThemeCrystal => 'Cristal';

  @override
  String get skinThemeCosmic => 'Cosmique';
}
