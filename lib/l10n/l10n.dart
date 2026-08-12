import 'package:flutter/widgets.dart';

import 'generated/app_localizations.dart';
import '../app/game_variant.dart';
import '../logic/daily_challenge.dart';

export 'generated/app_localizations.dart';

extension LocalizedBuildContext on BuildContext {
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      lookupAppLocalizations(const Locale('en'));
}

String localizedSkinName(AppLocalizations l10n, String id) => switch (id) {
  'classic' => l10n.skinClassic,
  'eclipse' => l10n.skinEclipse,
  'ember' => l10n.skinEmber,
  'comet' => l10n.skinComet,
  'halo' => l10n.skinHalo,
  'satellite' => l10n.skinSatellite,
  'vapor' => l10n.skinVapor,
  'pulse' => l10n.skinPulse,
  'quasar' => l10n.skinQuasar,
  'singularity' => l10n.skinSingularity,
  _ => id,
};

String localizedVariantSkinName(
  AppLocalizations l10n,
  GameVariant variant,
  String id,
) {
  final theme = switch (variant) {
    GameVariant.colorFun => l10n.skinThemeNeon,
    GameVariant.fruitFun => l10n.skinThemeOrchard,
    GameVariant.shapeFun => l10n.skinThemePrism,
    GameVariant.candyFun => l10n.skinThemeSugar,
    GameVariant.animalFun => l10n.skinThemeWild,
    GameVariant.gemFun => l10n.skinThemeCrystal,
    GameVariant.spaceFun => l10n.skinThemeCosmic,
  };
  return '$theme ${localizedSkinName(l10n, id)}';
}

String localizedMenuTagline(AppLocalizations l10n, GameVariant variant) =>
    switch (variant) {
      GameVariant.colorFun => l10n.menuTaglineColor,
      GameVariant.fruitFun => l10n.menuTaglineFruit,
      GameVariant.shapeFun => l10n.menuTaglineShape,
      GameVariant.candyFun => l10n.menuTaglineCandy,
      GameVariant.animalFun => l10n.menuTaglineAnimal,
      GameVariant.gemFun => l10n.menuTaglineGem,
      GameVariant.spaceFun => l10n.menuTaglineSpace,
    };

String localizedDailyMenuGoal(
  AppLocalizations l10n,
  GameVariant variant,
  DailyChallenge challenge,
) => switch (variant) {
  GameVariant.colorFun => l10n.dailyChallengeGoal(challenge.targetScore),
  GameVariant.fruitFun => l10n.dailyHarvestGoal(0, challenge.targetHarvest),
  GameVariant.shapeFun => l10n.dailyPrecisionGoal(0, challenge.targetPrecision),
  GameVariant.candyFun => l10n.dailySugarGoal(0, challenge.targetRushClears),
  GameVariant.animalFun => l10n.dailyShieldGoal(0, challenge.targetShields),
  GameVariant.gemFun => l10n.dailyCrystalGoal(0, challenge.targetCrowns),
  GameVariant.spaceFun => l10n.dailyOrbitGoal(0, challenge.targetOrbits),
};
