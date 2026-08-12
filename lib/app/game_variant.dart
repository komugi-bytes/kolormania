import 'dart:ui';

enum GameVariant {
  colorFun,
  fruitFun,
  shapeFun,
  candyFun,
  animalFun,
  gemFun,
  spaceFun,
}

enum IdentityStyle { color, fruit, shape, candy, animal, gem, space }

enum BackgroundStyle {
  neon,
  orchard,
  geometry,
  candyland,
  forest,
  crystal,
  space,
}

enum ParticleStyle { sparks, droplets, polygons, sugar, paws, shards, comets }

enum CollectibleStyle { star, fruit, shape, candy, paw, diamond, energy }

enum MenuHeroStyle {
  neonPortal,
  orchardBasket,
  blueprintPrism,
  sugarWheel,
  forestTotem,
  crystalCrown,
  orbitalMission,
}

enum MenuSurfaceStyle {
  neonGlass,
  organic,
  technical,
  glossy,
  woodland,
  faceted,
  cockpit,
}

class MenuPresentation {
  const MenuPresentation({
    required this.heroStyle,
    required this.surfaceStyle,
    required this.accentIndex,
  });

  final MenuHeroStyle heroStyle;
  final MenuSurfaceStyle surfaceStyle;
  final int accentIndex;
}

class GameVariantConfig {
  const GameVariantConfig({
    required this.id,
    required this.displayName,
    required this.wordmarkFirst,
    required this.wordmark,
    required this.identityStyle,
    required this.gameColors,
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.backgroundStyle,
    required this.particleStyle,
    required this.collectibleStyle,
    required this.audioDirectory,
    required this.skinTheme,
    required this.menu,
    this.perfectComboEnabled = false,
    this.harvestBasketEnabled = false,
    this.dailyChallengeEnabled = false,
    this.precisionPassEnabled = false,
    this.sugarRushEnabled = false,
    this.packShieldEnabled = false,
    this.crystalForgeEnabled = false,
    this.orbitCadenceEnabled = false,
  });

  final String id;
  final String displayName;
  final String wordmarkFirst;
  final String wordmark;
  final IdentityStyle identityStyle;
  final List<Color> gameColors;
  final Color backgroundTop;
  final Color backgroundBottom;
  final BackgroundStyle backgroundStyle;
  final ParticleStyle particleStyle;
  final CollectibleStyle collectibleStyle;
  final String audioDirectory;
  final String skinTheme;
  final MenuPresentation menu;
  final bool perfectComboEnabled;
  final bool harvestBasketEnabled;
  final bool dailyChallengeEnabled;
  final bool precisionPassEnabled;
  final bool sugarRushEnabled;
  final bool packShieldEnabled;
  final bool crystalForgeEnabled;
  final bool orbitCadenceEnabled;

  bool get paintsIdentityGlyph => identityStyle != IdentityStyle.color;
  Color color(int index) => gameColors[index % gameColors.length];
}

const _neon = [
  Color(0xFFFF3C7E),
  Color(0xFF00E5FF),
  Color(0xFFFFC542),
  Color(0xFFA855F7),
];

extension GameVariantX on GameVariant {
  GameVariantConfig get config => switch (this) {
    GameVariant.colorFun => const GameVariantConfig(
      id: 'colorfun',
      displayName: 'Color Fun',
      wordmarkFirst: 'COLOR',
      wordmark: 'COLORFUN',
      identityStyle: IdentityStyle.color,
      gameColors: _neon,
      backgroundTop: Color(0xFF151428),
      backgroundBottom: Color(0xFF0B0B12),
      backgroundStyle: BackgroundStyle.neon,
      particleStyle: ParticleStyle.sparks,
      collectibleStyle: CollectibleStyle.star,
      audioDirectory: 'colorfun',
      skinTheme: 'Neon',
      menu: MenuPresentation(
        heroStyle: MenuHeroStyle.neonPortal,
        surfaceStyle: MenuSurfaceStyle.neonGlass,
        accentIndex: 1,
      ),
      perfectComboEnabled: true,
      dailyChallengeEnabled: true,
    ),
    GameVariant.fruitFun => const GameVariantConfig(
      id: 'fruitfun',
      displayName: 'Fruit Fun',
      wordmarkFirst: 'FRUIT',
      wordmark: 'FRUIT FUN',
      identityStyle: IdentityStyle.fruit,
      gameColors: [
        Color(0xFFFF4F64),
        Color(0xFF36C9FF),
        Color(0xFFFFD84D),
        Color(0xFF9B5DE5),
      ],
      backgroundTop: Color(0xFF183527),
      backgroundBottom: Color(0xFF08150F),
      backgroundStyle: BackgroundStyle.orchard,
      particleStyle: ParticleStyle.droplets,
      collectibleStyle: CollectibleStyle.fruit,
      audioDirectory: 'fruitfun',
      skinTheme: 'Orchard',
      menu: MenuPresentation(
        heroStyle: MenuHeroStyle.orchardBasket,
        surfaceStyle: MenuSurfaceStyle.organic,
        accentIndex: 2,
      ),
      harvestBasketEnabled: true,
      dailyChallengeEnabled: true,
    ),
    GameVariant.shapeFun => const GameVariantConfig(
      id: 'shapefun',
      displayName: 'Shape Fun',
      wordmarkFirst: 'SHAPE',
      wordmark: 'SHAPE FUN',
      identityStyle: IdentityStyle.shape,
      gameColors: [
        Color(0xFFFF5A5F),
        Color(0xFF00CFFF),
        Color(0xFFFFD23F),
        Color(0xFF9B5DE5),
      ],
      backgroundTop: Color(0xFF142941),
      backgroundBottom: Color(0xFF080D18),
      backgroundStyle: BackgroundStyle.geometry,
      particleStyle: ParticleStyle.polygons,
      collectibleStyle: CollectibleStyle.shape,
      audioDirectory: 'shapefun',
      skinTheme: 'Prism',
      menu: MenuPresentation(
        heroStyle: MenuHeroStyle.blueprintPrism,
        surfaceStyle: MenuSurfaceStyle.technical,
        accentIndex: 1,
      ),
      precisionPassEnabled: true,
      dailyChallengeEnabled: true,
    ),
    GameVariant.candyFun => const GameVariantConfig(
      id: 'candyfun',
      displayName: 'Candy Fun',
      wordmarkFirst: 'CANDY',
      wordmark: 'CANDY FUN',
      identityStyle: IdentityStyle.candy,
      gameColors: [
        Color(0xFFFF5C8A),
        Color(0xFF38D9FF),
        Color(0xFFFFD166),
        Color(0xFFB15CFF),
      ],
      backgroundTop: Color(0xFF3B183F),
      backgroundBottom: Color(0xFF140A1A),
      backgroundStyle: BackgroundStyle.candyland,
      particleStyle: ParticleStyle.sugar,
      collectibleStyle: CollectibleStyle.candy,
      audioDirectory: 'candyfun',
      skinTheme: 'Sugar',
      menu: MenuPresentation(
        heroStyle: MenuHeroStyle.sugarWheel,
        surfaceStyle: MenuSurfaceStyle.glossy,
        accentIndex: 0,
      ),
      sugarRushEnabled: true,
      dailyChallengeEnabled: true,
    ),
    GameVariant.animalFun => const GameVariantConfig(
      id: 'animalfun',
      displayName: 'Animal Fun',
      wordmarkFirst: 'ANIMAL',
      wordmark: 'ANIMAL FUN',
      identityStyle: IdentityStyle.animal,
      gameColors: [
        Color(0xFFFF6B4A),
        Color(0xFF31C7E8),
        Color(0xFFFFD43B),
        Color(0xFF9B62D9),
      ],
      backgroundTop: Color(0xFF29462B),
      backgroundBottom: Color(0xFF0B170D),
      backgroundStyle: BackgroundStyle.forest,
      particleStyle: ParticleStyle.paws,
      collectibleStyle: CollectibleStyle.paw,
      audioDirectory: 'animalfun',
      skinTheme: 'Wild',
      menu: MenuPresentation(
        heroStyle: MenuHeroStyle.forestTotem,
        surfaceStyle: MenuSurfaceStyle.woodland,
        accentIndex: 2,
      ),
      packShieldEnabled: true,
      dailyChallengeEnabled: true,
    ),
    GameVariant.gemFun => const GameVariantConfig(
      id: 'gemfun',
      displayName: 'Gem Fun',
      wordmarkFirst: 'GEM',
      wordmark: 'GEM FUN',
      identityStyle: IdentityStyle.gem,
      gameColors: [
        Color(0xFFFF3158),
        Color(0xFF00D9FF),
        Color(0xFFFFC928),
        Color(0xFF9D3CFF),
      ],
      backgroundTop: Color(0xFF21184A),
      backgroundBottom: Color(0xFF090716),
      backgroundStyle: BackgroundStyle.crystal,
      particleStyle: ParticleStyle.shards,
      collectibleStyle: CollectibleStyle.diamond,
      audioDirectory: 'gemfun',
      skinTheme: 'Crystal',
      menu: MenuPresentation(
        heroStyle: MenuHeroStyle.crystalCrown,
        surfaceStyle: MenuSurfaceStyle.faceted,
        accentIndex: 1,
      ),
      crystalForgeEnabled: true,
      dailyChallengeEnabled: true,
    ),
    GameVariant.spaceFun => const GameVariantConfig(
      id: 'spacefun',
      displayName: 'Space Fun',
      wordmarkFirst: 'SPACE',
      wordmark: 'SPACE FUN',
      identityStyle: IdentityStyle.space,
      gameColors: [
        Color(0xFFFF5A58),
        Color(0xFF00CFFF),
        Color(0xFFFFD43B),
        Color(0xFF8F5CFF),
      ],
      backgroundTop: Color(0xFF101B46),
      backgroundBottom: Color(0xFF03050F),
      backgroundStyle: BackgroundStyle.space,
      particleStyle: ParticleStyle.comets,
      collectibleStyle: CollectibleStyle.energy,
      audioDirectory: 'spacefun',
      skinTheme: 'Cosmic',
      menu: MenuPresentation(
        heroStyle: MenuHeroStyle.orbitalMission,
        surfaceStyle: MenuSurfaceStyle.cockpit,
        accentIndex: 1,
      ),
      orbitCadenceEnabled: true,
      dailyChallengeEnabled: true,
    ),
  };

  String get id => config.id;
  String get displayName => config.displayName;
  String get wordmarkFirst => config.wordmarkFirst;
  String get wordmark => config.wordmark;
  List<Color> get gameColors => config.gameColors;
  Color color(int index) => config.color(index);
}
