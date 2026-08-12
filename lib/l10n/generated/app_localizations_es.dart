// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Colorfun';

  @override
  String get progress => 'Progreso';

  @override
  String get journey => 'VIAJE';

  @override
  String get collection => 'COLECCIÓN';

  @override
  String discoveryNumber(int number) {
    return 'Descubrimiento $number';
  }

  @override
  String levelReward(int level) {
    return 'Insignia de nivel $level';
  }

  @override
  String get missions => 'MISIONES';

  @override
  String get achievements => 'LOGROS';

  @override
  String get chooseMode => 'ELIGE UN MODO';

  @override
  String get classicMode => 'Clásico';

  @override
  String get sprintMode => 'Sprint';

  @override
  String get precisionMode => 'Precisión';

  @override
  String get zenMode => 'Zen';

  @override
  String get oneLifeMode => 'Una vida';

  @override
  String get classicModeDescription => 'La escalada infinita original';

  @override
  String get sprintModeDescription => 'Consigue el máximo en 60 segundos';

  @override
  String get precisionModeDescription => 'Solo puntúan los pases limpios';

  @override
  String get zenModeDescription => 'Se perdonan tres errores';

  @override
  String get oneLifeModeDescription => 'Sin revivir; cada salto cuenta';

  @override
  String levelLabel(int level) {
    return 'NIVEL $level';
  }

  @override
  String xpProgress(int current, int target) {
    return '$current/$target XP';
  }

  @override
  String collectionProgress(int unlocked, int total) {
    return '$unlocked/$total DESCUBIERTOS';
  }

  @override
  String get dailyMissions => 'MISIONES DIARIAS';

  @override
  String get weeklyMission => 'DESAFÍO SEMANAL';

  @override
  String missionProgress(int current, int target) {
    return '$current/$target';
  }

  @override
  String get completed => 'COMPLETADO';

  @override
  String get locked => 'BLOQUEADO';

  @override
  String unlockAtLevel(int level) {
    return 'Se desbloquea en el nivel $level';
  }

  @override
  String nextReward(String reward) {
    return 'SIGUIENTE: $reward';
  }

  @override
  String runXpEarned(int xp) {
    return '+$xp XP ESTA PARTIDA';
  }

  @override
  String ghostTarget(int score) {
    return 'FANTASMA PERSONAL $score';
  }

  @override
  String get newDiscovery => 'NUEVO DESCUBRIMIENTO';

  @override
  String get viewProgress => 'VER PROGRESO';

  @override
  String missionScoreGoal(int target) {
    return 'Consigue $target puntos';
  }

  @override
  String missionObstacleGoal(int target) {
    return 'Supera $target obstáculos';
  }

  @override
  String missionCollectibleGoal(int target) {
    return 'Recoge $target objetos';
  }

  @override
  String missionSignatureGoal(int target) {
    return 'Completa $target acciones especiales';
  }

  @override
  String missionRunGoal(int target) {
    return 'Completa $target partidas';
  }

  @override
  String get play => 'JUGAR';

  @override
  String get shop => 'Tienda';

  @override
  String get howToPlay => 'CÓMO JUGAR';

  @override
  String get howToPlayAction => 'Cómo jugar';

  @override
  String get settings => 'AJUSTES';

  @override
  String get settingsAction => 'Ajustes';

  @override
  String get backToMenu => 'Volver al menú';

  @override
  String get tapPlayToBegin => 'PULSA JUGAR PARA EMPEZAR';

  @override
  String get best => 'RÉCORD';

  @override
  String get pause => 'Pausa';

  @override
  String get tapToStart => 'TOCA PARA EMPEZAR';

  @override
  String get paused => 'EN PAUSA';

  @override
  String get resume => 'CONTINUAR';

  @override
  String get restart => 'REINICIAR';

  @override
  String get menu => 'MENÚ';

  @override
  String get music => 'Música';

  @override
  String get soundEffects => 'Efectos de sonido';

  @override
  String get revive => 'REVIVIR';

  @override
  String get retry => 'REINTENTAR';

  @override
  String get newBest => 'NUEVO RÉCORD';

  @override
  String get score => 'PUNTUACIÓN';

  @override
  String bestScore(int score) {
    return 'RÉCORD $score';
  }

  @override
  String starsThisRun(int count) {
    return '+$count esta partida';
  }

  @override
  String get tutorialJumpTitle => 'TOCA PARA SALTAR';

  @override
  String get tutorialJumpBody => 'La gravedad nunca se detiene. Tú tampoco.';

  @override
  String get tutorialMatchTitle => 'IGUALA EL COLOR';

  @override
  String get tutorialMatchBody => 'Solo puedes atravesar la sección que coincida con el color de tu bola.';

  @override
  String get fruitTutorialMatchTitle => 'IGUALA LA FRUTA';

  @override
  String get fruitTutorialMatchBody => 'Solo puedes atravesar la sección marcada con tu fruta.';

  @override
  String get shapeTutorialMatchTitle => 'IGUALA LA FORMA';

  @override
  String get shapeTutorialMatchBody => 'Solo puedes atravesar la sección marcada con tu forma.';

  @override
  String get candyTutorialMatchTitle => 'IGUALA EL CARAMELO';

  @override
  String get candyTutorialMatchBody => 'Solo puedes atravesar la sección marcada con tu caramelo.';

  @override
  String get animalTutorialMatchTitle => 'IGUALA EL ANIMAL';

  @override
  String get animalTutorialMatchBody => 'Solo puedes atravesar la sección marcada con tu animal.';

  @override
  String get gemTutorialMatchTitle => 'IGUALA LA GEMA';

  @override
  String get gemTutorialMatchBody => 'Solo puedes atravesar la sección marcada con tu gema.';

  @override
  String get spaceTutorialMatchTitle => 'IGUALA EL SÍMBOLO ESPACIAL';

  @override
  String get spaceTutorialMatchBody => 'Solo puedes atravesar la sección marcada con tu símbolo espacial.';

  @override
  String get tutorialSwitcherTitle => 'TOMA EL CAMBIADOR';

  @override
  String get tutorialSwitcherBody => 'El disco multicolor cambia el color de tu bola.';

  @override
  String get fruitTutorialSwitcherTitle => 'TOMA EL MEZCLADOR';

  @override
  String get fruitTutorialSwitcherBody => 'La rueda de frutas cambia la fruta que eres.';

  @override
  String get shapeTutorialSwitcherTitle => 'TOMA EL MEZCLADOR';

  @override
  String get shapeTutorialSwitcherBody => 'La rueda de formas cambia la forma que eres.';

  @override
  String get candyTutorialSwitcherTitle => 'TOMA EL MEZCLADOR';

  @override
  String get candyTutorialSwitcherBody => 'La rueda de caramelos cambia el caramelo que eres.';

  @override
  String get animalTutorialSwitcherTitle => 'TOMA EL MEZCLADOR';

  @override
  String get animalTutorialSwitcherBody => 'La rueda de animales cambia el animal que eres.';

  @override
  String get gemTutorialSwitcherTitle => 'TOMA EL MEZCLADOR';

  @override
  String get gemTutorialSwitcherBody => 'La rueda de gemas cambia la gema que eres.';

  @override
  String get spaceTutorialSwitcherTitle => 'TOMA EL MEZCLADOR';

  @override
  String get spaceTutorialSwitcherBody => 'La rueda espacial cambia el símbolo que eres.';

  @override
  String get next => 'SIGUIENTE';

  @override
  String get skins => 'ASPECTOS';

  @override
  String get equipped => 'EQUIPADO';

  @override
  String get tapToWear => 'TOCA PARA EQUIPAR';

  @override
  String get haptics => 'Vibración';

  @override
  String get hapticsDescription => 'Vibrar al saltar y recoger objetos';

  @override
  String get colorSymbols => 'Símbolos de color';

  @override
  String get colorSymbolsDescription => 'Añade formas a los colores para distinguirlos';

  @override
  String get dailyChallenge => 'DESAFÍO DIARIO';

  @override
  String get menuTaglineColor => 'ENCADENA PASADAS PERFECTAS';

  @override
  String get menuTaglineFruit => 'COMPLETA LA COSECHA';

  @override
  String get menuTaglineShape => 'DOMINA EL ÁPICE';

  @override
  String get menuTaglineCandy => 'ACTIVA EL SUBIDÓN DE AZÚCAR';

  @override
  String get menuTaglineAnimal => 'CARGA EL ESCUDO DE MANADA';

  @override
  String get menuTaglineGem => 'FORJA LA CORONA DE CRISTAL';

  @override
  String get menuTaglineSpace => 'SINCRONIZA TUS ASISTENCIAS';

  @override
  String get dailyChallengeBadge => 'RECORRIDO DE HOY';

  @override
  String dailyChallengeGoal(int target) {
    return 'HOY · META $target';
  }

  @override
  String perfectCombo(int multiplier, int combo) {
    return 'PERFECTO ×$multiplier · $combo';
  }

  @override
  String get obstaclesClearedLabel => 'SUPERADOS';

  @override
  String get perfectPassesLabel => 'PERFECTOS';

  @override
  String get maxComboLabel => 'MEJOR RACHA';

  @override
  String dailyHarvestGoal(int collected, int target) {
    return 'HOY · $collected/$target FRUTAS';
  }

  @override
  String basketsFilled(int count) {
    return 'CESTAS $count';
  }

  @override
  String get fruitsCollectedLabel => 'FRUTAS';

  @override
  String get basketsFilledLabel => 'CESTAS';

  @override
  String get harvestBonusLabel => 'BONO';

  @override
  String dailyPrecisionGoal(int precise, int target) {
    return 'HOY · $precise/$target PRECISOS';
  }

  @override
  String blueprintsBuilt(int count) {
    return 'PLANOS $count';
  }

  @override
  String get precisionPassesLabel => 'PRECISOS';

  @override
  String get blueprintsLabel => 'PLANOS';

  @override
  String get bestPrecisionChainLabel => 'MEJOR RACHA';

  @override
  String sugarRushActive(int remaining) {
    return 'SUBIDÓN DE AZÚCAR ×2 · $remaining';
  }

  @override
  String sugarCharge(int charge, int total) {
    return 'AZÚCAR $charge/$total';
  }

  @override
  String dailySugarGoal(int clears, int target) {
    return 'HOY · $clears/$target CON SUBIDÓN';
  }

  @override
  String get sugarRushesLabel => 'SUBIDONES';

  @override
  String get rushClearsLabel => 'CON SUBIDÓN';

  @override
  String get sugarBonusLabel => 'BONO';

  @override
  String get packShieldReady => 'ESCUDO DE MANADA LISTO';

  @override
  String packShieldCharge(int charge, int total) {
    return 'MANADA $charge/$total';
  }

  @override
  String dailyShieldGoal(int shields, int target) {
    return 'HOY · $shields/$target ESCUDOS';
  }

  @override
  String get shieldsEarnedLabel => 'ESCUDOS';

  @override
  String get packRescuesLabel => 'RESCATES';

  @override
  String get rescueBonusLabel => 'BONO';

  @override
  String crystalForgeProgress(int chain, int total) {
    return 'FORJA $chain/$total';
  }

  @override
  String dailyCrystalGoal(int crowns, int target) {
    return 'HOY · $crowns/$target CORONAS';
  }

  @override
  String get polishedGemsLabel => 'PULIDAS';

  @override
  String get crystalCrownsLabel => 'CORONAS';

  @override
  String get crystalBonusLabel => 'BONO';

  @override
  String orbitCadenceProgress(int cadence, int total) {
    return 'ÓRBITA $cadence/$total';
  }

  @override
  String dailyOrbitGoal(int orbits, int target) {
    return 'HOY · $orbits/$target ÓRBITAS';
  }

  @override
  String get gravityAssistsLabel => 'ASISTENCIAS';

  @override
  String get orbitsCompletedLabel => 'ÓRBITAS';

  @override
  String get orbitBonusLabel => 'BONO';

  @override
  String get resetProgress => 'BORRAR PROGRESO';

  @override
  String get resetWarning => 'Esto borra tu viaje, misiones, colección, puntuaciones, estrellas y aspectos. No se puede deshacer.';

  @override
  String get cancel => 'CANCELAR';

  @override
  String get erase => 'BORRAR';

  @override
  String get credits => 'COLORFUN — CREADO CON FLUTTER & FLAME';

  @override
  String get fruitCredits => 'FRUIT FUN — CREADO CON FLUTTER & FLAME';

  @override
  String get shapeCredits => 'SHAPE FUN — CREADO CON FLUTTER & FLAME';

  @override
  String get candyCredits => 'CANDY FUN — CREADO CON FLUTTER & FLAME';

  @override
  String get animalCredits => 'ANIMAL FUN — CREADO CON FLUTTER & FLAME';

  @override
  String get gemCredits => 'GEM FUN — CREADO CON FLUTTER & FLAME';

  @override
  String get spaceCredits => 'SPACE FUN — CREADO CON FLUTTER & FLAME';

  @override
  String get skinClassic => 'Clásico';

  @override
  String get skinEclipse => 'Eclipse';

  @override
  String get skinEmber => 'Brasa';

  @override
  String get skinComet => 'Cometa';

  @override
  String get skinHalo => 'Halo';

  @override
  String get skinSatellite => 'Satélite';

  @override
  String get skinVapor => 'Vapor';

  @override
  String get skinPulse => 'Pulso';

  @override
  String get skinQuasar => 'Cuásar';

  @override
  String get skinSingularity => 'Singularidad';

  @override
  String get skinThemeNeon => 'Neón';

  @override
  String get skinThemeOrchard => 'Huerto';

  @override
  String get skinThemePrism => 'Prisma';

  @override
  String get skinThemeSugar => 'Azúcar';

  @override
  String get skinThemeWild => 'Salvaje';

  @override
  String get skinThemeCrystal => 'Cristal';

  @override
  String get skinThemeCosmic => 'Cósmico';
}
