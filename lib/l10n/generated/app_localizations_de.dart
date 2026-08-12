// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Colorfun';

  @override
  String get progress => 'Fortschritt';

  @override
  String get journey => 'REISE';

  @override
  String get collection => 'SAMMLUNG';

  @override
  String discoveryNumber(int number) {
    return 'Entdeckung $number';
  }

  @override
  String levelReward(int level) {
    return 'Abzeichen für Stufe $level';
  }

  @override
  String get missions => 'MISSIONEN';

  @override
  String get achievements => 'ERFOLGE';

  @override
  String get chooseMode => 'MODUS WÄHLEN';

  @override
  String get classicMode => 'Klassisch';

  @override
  String get sprintMode => 'Sprint';

  @override
  String get precisionMode => 'Präzision';

  @override
  String get zenMode => 'Zen';

  @override
  String get oneLifeMode => 'Ein Leben';

  @override
  String get classicModeDescription => 'Der ursprüngliche endlose Aufstieg';

  @override
  String get sprintModeDescription => 'Erziele in 60 Sekunden möglichst viel';

  @override
  String get precisionModeDescription => 'Nur saubere Durchgänge zählen';

  @override
  String get zenModeDescription => 'Drei Fehler werden verziehen';

  @override
  String get oneLifeModeDescription => 'Keine Wiederbelebung; jeder Sprung zählt';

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
    return '$unlocked/$total ENTDECKT';
  }

  @override
  String get dailyMissions => 'TAGESMISSIONEN';

  @override
  String get weeklyMission => 'WOCHENHERAUSFORDERUNG';

  @override
  String missionProgress(int current, int target) {
    return '$current/$target';
  }

  @override
  String get completed => 'ABGESCHLOSSEN';

  @override
  String get locked => 'GESPERRT';

  @override
  String unlockAtLevel(int level) {
    return 'Freigabe auf Level $level';
  }

  @override
  String nextReward(String reward) {
    return 'NÄCHSTES: $reward';
  }

  @override
  String runXpEarned(int xp) {
    return '+$xp XP IN DIESEM LAUF';
  }

  @override
  String ghostTarget(int score) {
    return 'PERSÖNLICHER GEIST $score';
  }

  @override
  String get newDiscovery => 'NEUE ENTDECKUNG';

  @override
  String get viewProgress => 'FORTSCHRITT ANSEHEN';

  @override
  String missionScoreGoal(int target) {
    return 'Erziele $target Punkte';
  }

  @override
  String missionObstacleGoal(int target) {
    return 'Überwinde $target Hindernisse';
  }

  @override
  String missionCollectibleGoal(int target) {
    return 'Sammle $target Objekte';
  }

  @override
  String missionSignatureGoal(int target) {
    return 'Schaffe $target Spezialaktionen';
  }

  @override
  String missionRunGoal(int target) {
    return 'Schließe $target Läufe ab';
  }

  @override
  String get play => 'SPIELEN';

  @override
  String get shop => 'Shop';

  @override
  String get howToPlay => 'SPIELANLEITUNG';

  @override
  String get howToPlayAction => 'Spielanleitung';

  @override
  String get settings => 'EINSTELLUNGEN';

  @override
  String get settingsAction => 'Einstellungen';

  @override
  String get backToMenu => 'Zurück zum Menü';

  @override
  String get tapPlayToBegin => 'ZUM START SPIELEN DRÜCKEN';

  @override
  String get best => 'REKORD';

  @override
  String get pause => 'Pause';

  @override
  String get tapToStart => 'ZUM START TIPPEN';

  @override
  String get paused => 'PAUSIERT';

  @override
  String get resume => 'FORTSETZEN';

  @override
  String get restart => 'NEUSTART';

  @override
  String get menu => 'MENÜ';

  @override
  String get music => 'Musik';

  @override
  String get soundEffects => 'Soundeffekte';

  @override
  String get revive => 'WIEDERBELEBEN';

  @override
  String get retry => 'NOCH EINMAL';

  @override
  String get newBest => 'NEUER REKORD';

  @override
  String get score => 'PUNKTE';

  @override
  String bestScore(int score) {
    return 'REKORD $score';
  }

  @override
  String starsThisRun(int count) {
    return '+$count in dieser Runde';
  }

  @override
  String get tutorialJumpTitle => 'ZUM SPRINGEN TIPPEN';

  @override
  String get tutorialJumpBody => 'Die Schwerkraft stoppt nie. Du auch nicht.';

  @override
  String get tutorialMatchTitle => 'FARBE ABGLEICHEN';

  @override
  String get tutorialMatchBody => 'Du kannst nur den Abschnitt in der Farbe deines Balls durchqueren.';

  @override
  String get fruitTutorialMatchTitle => 'FRUCHT ABGLEICHEN';

  @override
  String get fruitTutorialMatchBody => 'Du kannst nur den mit deiner Frucht markierten Abschnitt durchqueren.';

  @override
  String get shapeTutorialMatchTitle => 'FORM ABGLEICHEN';

  @override
  String get shapeTutorialMatchBody => 'Du kannst nur den mit deiner Form markierten Abschnitt durchqueren.';

  @override
  String get candyTutorialMatchTitle => 'SÜSSIGKEIT ABGLEICHEN';

  @override
  String get candyTutorialMatchBody => 'Du kannst nur den mit deiner Süßigkeit markierten Abschnitt durchqueren.';

  @override
  String get animalTutorialMatchTitle => 'TIER ABGLEICHEN';

  @override
  String get animalTutorialMatchBody => 'Du kannst nur den mit deinem Tier markierten Abschnitt durchqueren.';

  @override
  String get gemTutorialMatchTitle => 'EDELSTEIN ABGLEICHEN';

  @override
  String get gemTutorialMatchBody => 'Du kannst nur den mit deinem Edelstein markierten Abschnitt durchqueren.';

  @override
  String get spaceTutorialMatchTitle => 'WELTRAUMSYMBOL ABGLEICHEN';

  @override
  String get spaceTutorialMatchBody => 'Du kannst nur den mit deinem Weltraumsymbol markierten Abschnitt durchqueren.';

  @override
  String get tutorialSwitcherTitle => 'FARBWECHSLER NEHMEN';

  @override
  String get tutorialSwitcherBody => 'Die mehrfarbige Scheibe ändert die Farbe deines Balls.';

  @override
  String get fruitTutorialSwitcherTitle => 'FRUCHTMIXER NEHMEN';

  @override
  String get fruitTutorialSwitcherBody => 'Das Fruchtrad ändert, welche Frucht du bist.';

  @override
  String get shapeTutorialSwitcherTitle => 'FORMMIXER NEHMEN';

  @override
  String get shapeTutorialSwitcherBody => 'Das Formenrad ändert, welche Form du bist.';

  @override
  String get candyTutorialSwitcherTitle => 'SÜSSIGKEITEN-MIXER NEHMEN';

  @override
  String get candyTutorialSwitcherBody => 'Das Süßigkeitenrad ändert, welche Süßigkeit du bist.';

  @override
  String get animalTutorialSwitcherTitle => 'TIERMIXER NEHMEN';

  @override
  String get animalTutorialSwitcherBody => 'Das Tierrad ändert, welches Tier du bist.';

  @override
  String get gemTutorialSwitcherTitle => 'EDELSTEINMIXER NEHMEN';

  @override
  String get gemTutorialSwitcherBody => 'Das Edelsteinrad ändert, welcher Edelstein du bist.';

  @override
  String get spaceTutorialSwitcherTitle => 'WELTRAUMMIXER NEHMEN';

  @override
  String get spaceTutorialSwitcherBody => 'Das Weltraumrad ändert, welches Symbol du bist.';

  @override
  String get next => 'WEITER';

  @override
  String get skins => 'SKINS';

  @override
  String get equipped => 'AUSGERÜSTET';

  @override
  String get tapToWear => 'ZUM ANLEGEN TIPPEN';

  @override
  String get haptics => 'Vibration';

  @override
  String get hapticsDescription => 'Bei Sprüngen und Sammelobjekten vibrieren';

  @override
  String get colorSymbols => 'Farbsymbole';

  @override
  String get colorSymbolsDescription => 'Fügt Farben Formen hinzu, damit sie leichter erkennbar sind';

  @override
  String get dailyChallenge => 'TAGESHERAUSFORDERUNG';

  @override
  String get menuTaglineColor => 'VERKETTE PERFEKTE PASSAGEN';

  @override
  String get menuTaglineFruit => 'VOLLENDE DIE ERNTE';

  @override
  String get menuTaglineShape => 'MEISTERE DEN SCHEITELPUNKT';

  @override
  String get menuTaglineCandy => 'AKTIVIERE DEN ZUCKERRAUSCH';

  @override
  String get menuTaglineAnimal => 'LADE DAS RUDELSCHILD';

  @override
  String get menuTaglineGem => 'SCHMIEDE DIE KRISTALLKRONE';

  @override
  String get menuTaglineSpace => 'TAKTE DEINE GRAVITATIONSASSISTS';

  @override
  String get dailyChallengeBadge => 'HEUTIGER PARCOURS';

  @override
  String dailyChallengeGoal(int target) {
    return 'HEUTE · ZIEL $target';
  }

  @override
  String perfectCombo(int multiplier, int combo) {
    return 'PERFEKT ×$multiplier · $combo';
  }

  @override
  String get obstaclesClearedLabel => 'GESCHAFFT';

  @override
  String get perfectPassesLabel => 'PERFEKT';

  @override
  String get maxComboLabel => 'BESTE SERIE';

  @override
  String dailyHarvestGoal(int collected, int target) {
    return 'HEUTE · $collected/$target FRÜCHTE';
  }

  @override
  String basketsFilled(int count) {
    return 'KÖRBE $count';
  }

  @override
  String get fruitsCollectedLabel => 'FRÜCHTE';

  @override
  String get basketsFilledLabel => 'KÖRBE';

  @override
  String get harvestBonusLabel => 'BONUS';

  @override
  String dailyPrecisionGoal(int precise, int target) {
    return 'HEUTE · $precise/$target PRÄZISE';
  }

  @override
  String blueprintsBuilt(int count) {
    return 'BAUPLÄNE $count';
  }

  @override
  String get precisionPassesLabel => 'PRÄZISE';

  @override
  String get blueprintsLabel => 'BAUPLÄNE';

  @override
  String get bestPrecisionChainLabel => 'BESTE SERIE';

  @override
  String sugarRushActive(int remaining) {
    return 'ZUCKERRAUSCH ×2 · $remaining';
  }

  @override
  String sugarCharge(int charge, int total) {
    return 'ZUCKER $charge/$total';
  }

  @override
  String dailySugarGoal(int clears, int target) {
    return 'HEUTE · $clears/$target IM RAUSCH';
  }

  @override
  String get sugarRushesLabel => 'RÄUSCHE';

  @override
  String get rushClearsLabel => 'IM RAUSCH';

  @override
  String get sugarBonusLabel => 'BONUS';

  @override
  String get packShieldReady => 'RUDELSCHILD BEREIT';

  @override
  String packShieldCharge(int charge, int total) {
    return 'RUDEL $charge/$total';
  }

  @override
  String dailyShieldGoal(int shields, int target) {
    return 'HEUTE · $shields/$target SCHILDE';
  }

  @override
  String get shieldsEarnedLabel => 'SCHILDE';

  @override
  String get packRescuesLabel => 'RETTUNGEN';

  @override
  String get rescueBonusLabel => 'BONUS';

  @override
  String crystalForgeProgress(int chain, int total) {
    return 'SCHMIEDE $chain/$total';
  }

  @override
  String dailyCrystalGoal(int crowns, int target) {
    return 'HEUTE · $crowns/$target KRONEN';
  }

  @override
  String get polishedGemsLabel => 'POLIERT';

  @override
  String get crystalCrownsLabel => 'KRONEN';

  @override
  String get crystalBonusLabel => 'BONUS';

  @override
  String orbitCadenceProgress(int cadence, int total) {
    return 'ORBIT $cadence/$total';
  }

  @override
  String dailyOrbitGoal(int orbits, int target) {
    return 'HEUTE · $orbits/$target UMLÄUFE';
  }

  @override
  String get gravityAssistsLabel => 'ASSISTS';

  @override
  String get orbitsCompletedLabel => 'UMLÄUFE';

  @override
  String get orbitBonusLabel => 'BONUS';

  @override
  String get resetProgress => 'FORTSCHRITT LÖSCHEN';

  @override
  String get resetWarning => 'Dies löscht Reise, Missionen, Sammlung, Punkte, Sterne und Skins. Dies kann nicht rückgängig gemacht werden.';

  @override
  String get cancel => 'ABBRECHEN';

  @override
  String get erase => 'LÖSCHEN';

  @override
  String get credits => 'COLORFUN — ERSTELLT MIT FLUTTER & FLAME';

  @override
  String get fruitCredits => 'FRUIT FUN — ERSTELLT MIT FLUTTER & FLAME';

  @override
  String get shapeCredits => 'SHAPE FUN — ERSTELLT MIT FLUTTER & FLAME';

  @override
  String get candyCredits => 'CANDY FUN — ERSTELLT MIT FLUTTER & FLAME';

  @override
  String get animalCredits => 'ANIMAL FUN — ERSTELLT MIT FLUTTER & FLAME';

  @override
  String get gemCredits => 'GEM FUN — ERSTELLT MIT FLUTTER & FLAME';

  @override
  String get spaceCredits => 'SPACE FUN — ERSTELLT MIT FLUTTER & FLAME';

  @override
  String get skinClassic => 'Klassisch';

  @override
  String get skinEclipse => 'Finsternis';

  @override
  String get skinEmber => 'Glut';

  @override
  String get skinComet => 'Komet';

  @override
  String get skinHalo => 'Halo';

  @override
  String get skinSatellite => 'Satellit';

  @override
  String get skinVapor => 'Dunst';

  @override
  String get skinPulse => 'Puls';

  @override
  String get skinQuasar => 'Quasar';

  @override
  String get skinSingularity => 'Singularität';

  @override
  String get skinThemeNeon => 'Neon';

  @override
  String get skinThemeOrchard => 'Obstgarten';

  @override
  String get skinThemePrism => 'Prisma';

  @override
  String get skinThemeSugar => 'Zucker';

  @override
  String get skinThemeWild => 'Wild';

  @override
  String get skinThemeCrystal => 'Kristall';

  @override
  String get skinThemeCosmic => 'Kosmisch';
}
