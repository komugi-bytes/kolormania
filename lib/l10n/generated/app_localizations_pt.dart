// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Colorfun';

  @override
  String get progress => 'Progresso';

  @override
  String get journey => 'JORNADA';

  @override
  String get collection => 'COLEÇÃO';

  @override
  String discoveryNumber(int number) {
    return 'Descoberta $number';
  }

  @override
  String levelReward(int level) {
    return 'Emblema do nível $level';
  }

  @override
  String get missions => 'MISSÕES';

  @override
  String get achievements => 'CONQUISTAS';

  @override
  String get chooseMode => 'ESCOLHA UM MODO';

  @override
  String get classicMode => 'Clássico';

  @override
  String get sprintMode => 'Sprint';

  @override
  String get precisionMode => 'Precisão';

  @override
  String get zenMode => 'Zen';

  @override
  String get oneLifeMode => 'Uma vida';

  @override
  String get classicModeDescription => 'A escalada infinita original';

  @override
  String get sprintModeDescription => 'Marque o máximo em 60 segundos';

  @override
  String get precisionModeDescription => 'Só passagens perfeitas pontuam';

  @override
  String get zenModeDescription => 'Três erros são perdoados';

  @override
  String get oneLifeModeDescription => 'Sem reviver; cada salto conta';

  @override
  String levelLabel(int level) {
    return 'NÍVEL $level';
  }

  @override
  String xpProgress(int current, int target) {
    return '$current/$target XP';
  }

  @override
  String collectionProgress(int unlocked, int total) {
    return '$unlocked/$total DESCOBERTOS';
  }

  @override
  String get dailyMissions => 'MISSÕES DIÁRIAS';

  @override
  String get weeklyMission => 'DESAFIO SEMANAL';

  @override
  String missionProgress(int current, int target) {
    return '$current/$target';
  }

  @override
  String get completed => 'CONCLUÍDO';

  @override
  String get locked => 'BLOQUEADO';

  @override
  String unlockAtLevel(int level) {
    return 'Desbloqueia no nível $level';
  }

  @override
  String nextReward(String reward) {
    return 'PRÓXIMO: $reward';
  }

  @override
  String runXpEarned(int xp) {
    return '+$xp XP NESTA PARTIDA';
  }

  @override
  String ghostTarget(int score) {
    return 'FANTASMA PESSOAL $score';
  }

  @override
  String get newDiscovery => 'NOVA DESCOBERTA';

  @override
  String get viewProgress => 'VER PROGRESSO';

  @override
  String missionScoreGoal(int target) {
    return 'Marque $target pontos';
  }

  @override
  String missionObstacleGoal(int target) {
    return 'Supere $target obstáculos';
  }

  @override
  String missionCollectibleGoal(int target) {
    return 'Colete $target itens';
  }

  @override
  String missionSignatureGoal(int target) {
    return 'Complete $target ações especiais';
  }

  @override
  String missionRunGoal(int target) {
    return 'Complete $target partidas';
  }

  @override
  String get play => 'JOGAR';

  @override
  String get shop => 'Loja';

  @override
  String get howToPlay => 'COMO JOGAR';

  @override
  String get howToPlayAction => 'Como jogar';

  @override
  String get settings => 'DEFINIÇÕES';

  @override
  String get settingsAction => 'Definições';

  @override
  String get backToMenu => 'Voltar ao menu';

  @override
  String get tapPlayToBegin => 'TOQUE EM JOGAR';

  @override
  String get best => 'RECORDE';

  @override
  String get pause => 'Pausa';

  @override
  String get tapToStart => 'TOQUE PARA COMEÇAR';

  @override
  String get paused => 'EM PAUSA';

  @override
  String get resume => 'CONTINUAR';

  @override
  String get restart => 'RECOMEÇAR';

  @override
  String get menu => 'MENU';

  @override
  String get music => 'Música';

  @override
  String get soundEffects => 'Efeitos sonoros';

  @override
  String get revive => 'REVIVER';

  @override
  String get retry => 'TENTAR DE NOVO';

  @override
  String get newBest => 'NOVO RECORDE';

  @override
  String get score => 'PONTUAÇÃO';

  @override
  String bestScore(int score) {
    return 'RECORDE $score';
  }

  @override
  String starsThisRun(int count) {
    return '+$count nesta partida';
  }

  @override
  String get tutorialJumpTitle => 'TOQUE PARA SALTAR';

  @override
  String get tutorialJumpBody => 'A gravidade nunca para. Você também não.';

  @override
  String get tutorialMatchTitle => 'COMBINE A COR';

  @override
  String get tutorialMatchBody => 'Só pode atravessar a secção que tenha a cor da sua bola.';

  @override
  String get fruitTutorialMatchTitle => 'COMBINE A FRUTA';

  @override
  String get fruitTutorialMatchBody => 'Só pode atravessar a secção marcada com a sua fruta.';

  @override
  String get shapeTutorialMatchTitle => 'COMBINE A FORMA';

  @override
  String get shapeTutorialMatchBody => 'Só pode atravessar a secção marcada com a sua forma.';

  @override
  String get candyTutorialMatchTitle => 'COMBINE O DOCE';

  @override
  String get candyTutorialMatchBody => 'Só pode atravessar a secção marcada com o seu doce.';

  @override
  String get animalTutorialMatchTitle => 'COMBINE O ANIMAL';

  @override
  String get animalTutorialMatchBody => 'Só pode atravessar a secção marcada com o seu animal.';

  @override
  String get gemTutorialMatchTitle => 'COMBINE A GEMA';

  @override
  String get gemTutorialMatchBody => 'Só pode atravessar a secção marcada com a sua gema.';

  @override
  String get spaceTutorialMatchTitle => 'COMBINE O SÍMBOLO ESPACIAL';

  @override
  String get spaceTutorialMatchBody => 'Só pode atravessar a secção marcada com o seu símbolo espacial.';

  @override
  String get tutorialSwitcherTitle => 'APANHE O TROCADOR';

  @override
  String get tutorialSwitcherBody => 'O disco multicolor muda a cor da sua bola.';

  @override
  String get fruitTutorialSwitcherTitle => 'APANHE O MISTURADOR';

  @override
  String get fruitTutorialSwitcherBody => 'A roda de frutas muda a fruta que você é.';

  @override
  String get shapeTutorialSwitcherTitle => 'APANHE O MISTURADOR';

  @override
  String get shapeTutorialSwitcherBody => 'A roda de formas muda a forma que você é.';

  @override
  String get candyTutorialSwitcherTitle => 'APANHE O MISTURADOR';

  @override
  String get candyTutorialSwitcherBody => 'A roda de doces muda o doce que você é.';

  @override
  String get animalTutorialSwitcherTitle => 'APANHE O MISTURADOR';

  @override
  String get animalTutorialSwitcherBody => 'A roda de animais muda o animal que você é.';

  @override
  String get gemTutorialSwitcherTitle => 'APANHE O MISTURADOR';

  @override
  String get gemTutorialSwitcherBody => 'A roda de gemas muda a gema que você é.';

  @override
  String get spaceTutorialSwitcherTitle => 'APANHE O MISTURADOR';

  @override
  String get spaceTutorialSwitcherBody => 'A roda espacial muda o símbolo que você é.';

  @override
  String get next => 'SEGUINTE';

  @override
  String get skins => 'VISUAIS';

  @override
  String get equipped => 'EQUIPADO';

  @override
  String get tapToWear => 'TOQUE PARA EQUIPAR';

  @override
  String get haptics => 'Vibração';

  @override
  String get hapticsDescription => 'Vibrar nos saltos e nas recolhas';

  @override
  String get colorSymbols => 'Símbolos de cor';

  @override
  String get colorSymbolsDescription => 'Adiciona formas às cores para facilitar a combinação';

  @override
  String get dailyChallenge => 'DESAFIO DIÁRIO';

  @override
  String get menuTaglineColor => 'ENCADEIE PASSAGENS PERFEITAS';

  @override
  String get menuTaglineFruit => 'COMPLETE A COLHEITA';

  @override
  String get menuTaglineShape => 'DOMINE O ÁPICE';

  @override
  String get menuTaglineCandy => 'ATIVE A FEBRE DE AÇÚCAR';

  @override
  String get menuTaglineAnimal => 'CARREGUE O ESCUDO DA MATILHA';

  @override
  String get menuTaglineGem => 'FORJE A COROA DE CRISTAL';

  @override
  String get menuTaglineSpace => 'SINCRONIZE AS ASSISTÊNCIAS';

  @override
  String get dailyChallengeBadge => 'PERCURSO DE HOJE';

  @override
  String dailyChallengeGoal(int target) {
    return 'HOJE · META $target';
  }

  @override
  String perfectCombo(int multiplier, int combo) {
    return 'PERFEITO ×$multiplier · $combo';
  }

  @override
  String get obstaclesClearedLabel => 'SUPERADOS';

  @override
  String get perfectPassesLabel => 'PERFEITOS';

  @override
  String get maxComboLabel => 'MELHOR SÉRIE';

  @override
  String dailyHarvestGoal(int collected, int target) {
    return 'HOJE · $collected/$target FRUTAS';
  }

  @override
  String basketsFilled(int count) {
    return 'CESTOS $count';
  }

  @override
  String get fruitsCollectedLabel => 'FRUTAS';

  @override
  String get basketsFilledLabel => 'CESTOS';

  @override
  String get harvestBonusLabel => 'BÓNUS';

  @override
  String dailyPrecisionGoal(int precise, int target) {
    return 'HOJE · $precise/$target PRECISOS';
  }

  @override
  String blueprintsBuilt(int count) {
    return 'PLANTAS $count';
  }

  @override
  String get precisionPassesLabel => 'PRECISOS';

  @override
  String get blueprintsLabel => 'PLANTAS';

  @override
  String get bestPrecisionChainLabel => 'MELHOR SÉRIE';

  @override
  String sugarRushActive(int remaining) {
    return 'FEBRE DE AÇÚCAR ×2 · $remaining';
  }

  @override
  String sugarCharge(int charge, int total) {
    return 'AÇÚCAR $charge/$total';
  }

  @override
  String dailySugarGoal(int clears, int target) {
    return 'HOJE · $clears/$target NA FEBRE';
  }

  @override
  String get sugarRushesLabel => 'FEBRES';

  @override
  String get rushClearsLabel => 'NA FEBRE';

  @override
  String get sugarBonusLabel => 'BÓNUS';

  @override
  String get packShieldReady => 'ESCUDO DA MATILHA PRONTO';

  @override
  String packShieldCharge(int charge, int total) {
    return 'MATILHA $charge/$total';
  }

  @override
  String dailyShieldGoal(int shields, int target) {
    return 'HOJE · $shields/$target ESCUDOS';
  }

  @override
  String get shieldsEarnedLabel => 'ESCUDOS';

  @override
  String get packRescuesLabel => 'RESGATES';

  @override
  String get rescueBonusLabel => 'BÓNUS';

  @override
  String crystalForgeProgress(int chain, int total) {
    return 'FORJA $chain/$total';
  }

  @override
  String dailyCrystalGoal(int crowns, int target) {
    return 'HOJE · $crowns/$target COROAS';
  }

  @override
  String get polishedGemsLabel => 'POLIDAS';

  @override
  String get crystalCrownsLabel => 'COROAS';

  @override
  String get crystalBonusLabel => 'BÓNUS';

  @override
  String orbitCadenceProgress(int cadence, int total) {
    return 'ÓRBITA $cadence/$total';
  }

  @override
  String dailyOrbitGoal(int orbits, int target) {
    return 'HOJE · $orbits/$target ÓRBITAS';
  }

  @override
  String get gravityAssistsLabel => 'ASSISTÊNCIAS';

  @override
  String get orbitsCompletedLabel => 'ÓRBITAS';

  @override
  String get orbitBonusLabel => 'BÓNUS';

  @override
  String get resetProgress => 'REPOR PROGRESSO';

  @override
  String get resetWarning => 'Isto apaga a jornada, missões, coleção, pontuações, estrelas e visuais. Não pode ser desfeito.';

  @override
  String get cancel => 'CANCELAR';

  @override
  String get erase => 'APAGAR';

  @override
  String get credits => 'COLORFUN — CRIADO COM FLUTTER & FLAME';

  @override
  String get fruitCredits => 'FRUIT FUN — CRIADO COM FLUTTER & FLAME';

  @override
  String get shapeCredits => 'SHAPE FUN — CRIADO COM FLUTTER & FLAME';

  @override
  String get candyCredits => 'CANDY FUN — CRIADO COM FLUTTER & FLAME';

  @override
  String get animalCredits => 'ANIMAL FUN — CRIADO COM FLUTTER & FLAME';

  @override
  String get gemCredits => 'GEM FUN — CRIADO COM FLUTTER & FLAME';

  @override
  String get spaceCredits => 'SPACE FUN — CRIADO COM FLUTTER & FLAME';

  @override
  String get skinClassic => 'Clássico';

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
  String get skinQuasar => 'Quasar';

  @override
  String get skinSingularity => 'Singularidade';

  @override
  String get skinThemeNeon => 'Néon';

  @override
  String get skinThemeOrchard => 'Pomar';

  @override
  String get skinThemePrism => 'Prisma';

  @override
  String get skinThemeSugar => 'Açúcar';

  @override
  String get skinThemeWild => 'Selvagem';

  @override
  String get skinThemeCrystal => 'Cristal';

  @override
  String get skinThemeCosmic => 'Cósmico';
}
