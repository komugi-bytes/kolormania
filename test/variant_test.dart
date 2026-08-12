import 'dart:math';

import 'package:colorfun/app/game_variant.dart';
import 'package:colorfun/app/haptics.dart';
import 'package:colorfun/audio/audio_controller.dart';
import 'package:colorfun/data/in_memory_repositories.dart';
import 'package:colorfun/game/color_switch_game.dart';
import 'package:colorfun/game/world/obstacle_factory.dart';
import 'package:colorfun/logic/difficulty.dart';
import 'package:colorfun/main.dart';
import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('variants have independent product identity', () {
    expect(GameVariant.colorFun.displayName, 'Color Fun');
    expect(GameVariant.fruitFun.displayName, 'Fruit Fun');
    expect(GameVariant.shapeFun.displayName, 'Shape Fun');
    expect(GameVariant.candyFun.displayName, 'Candy Fun');
    expect(GameVariant.animalFun.displayName, 'Animal Fun');
    expect(GameVariant.gemFun.displayName, 'Gem Fun');
    expect(GameVariant.spaceFun.displayName, 'Space Fun');
    expect(GameVariant.colorFun.config.identityStyle, IdentityStyle.color);
    expect(GameVariant.fruitFun.config.identityStyle, IdentityStyle.fruit);
    expect(GameVariant.shapeFun.config.identityStyle, IdentityStyle.shape);
    expect(GameVariant.candyFun.config.identityStyle, IdentityStyle.candy);
    expect(GameVariant.animalFun.config.identityStyle, IdentityStyle.animal);
    expect(GameVariant.gemFun.config.identityStyle, IdentityStyle.gem);
    expect(GameVariant.spaceFun.config.identityStyle, IdentityStyle.space);
    expect(GameVariant.colorFun.config.paintsIdentityGlyph, isFalse);
    expect(GameVariant.shapeFun.config.paintsIdentityGlyph, isTrue);
    expect(GameVariant.colorFun.config.dailyChallengeEnabled, isTrue);
    expect(GameVariant.fruitFun.config.dailyChallengeEnabled, isTrue);
    expect(GameVariant.shapeFun.config.dailyChallengeEnabled, isTrue);
    expect(GameVariant.candyFun.config.dailyChallengeEnabled, isTrue);
    expect(GameVariant.animalFun.config.dailyChallengeEnabled, isTrue);
    expect(GameVariant.gemFun.config.dailyChallengeEnabled, isTrue);
    expect(GameVariant.spaceFun.config.dailyChallengeEnabled, isTrue);
    expect(
      GameVariant.values
          .map((variant) => variant.config.menu.heroStyle)
          .toSet(),
      hasLength(GameVariant.values.length),
    );
    expect(
      GameVariant.values
          .map((variant) => variant.config.menu.surfaceStyle)
          .toSet(),
      hasLength(GameVariant.values.length),
    );
    expect(
      GameVariant.values
          .map((variant) => variant.config.audioDirectory)
          .toSet(),
      hasLength(GameVariant.values.length),
    );
    expect(
      GameVariant.values
          .map((variant) => variant.config.backgroundStyle)
          .toSet(),
      hasLength(GameVariant.values.length),
    );
    expect(
      GameVariant.values
          .map((variant) => variant.config.collectibleStyle)
          .toSet(),
      hasLength(GameVariant.values.length),
    );
  });

  test(
    'fruit obstacle factory preserves mechanics and selects fruit rendering',
    () {
      const config = SpawnConfig(
        kind: ObstacleKind.circleRing,
        segments: 4,
        radius: 72,
        rotationSpeed: 0.5,
        gapAbovePrevious: 300,
      );
      final obstacle = const GameObstacleFactory(
        variant: GameVariant.fruitFun,
      ).create(config, Vector2.zero(), Random(7));

      expect(obstacle.variant, GameVariant.fruitFun);
      expect(obstacle.segmentColors.toSet(), {0, 1, 2, 3});
      expect(obstacle.config, same(config));
    },
  );

  testWidgets('Fruit Fun bootstrap reaches fruit-branded gameplay', (
    tester,
  ) async {
    await tester.pumpWidget(
      ColorfunApp(
        variant: GameVariant.fruitFun,
        settings: InMemorySettingsRepository(hasSeenTutorial: true),
        progress: InMemoryProgressRepository(),
        audio: const NullAudioController(),
        haptics: const NullHaptics(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();

    expect(find.text('FRUIT'), findsOneWidget);
    final game =
        tester
            .widget<GameWidget<ColorSwitchGame>>(
              find.byType(GameWidget<ColorSwitchGame>),
            )
            .game!;
    game.startRun();
    await tester.pump();

    expect(game.variant, GameVariant.fruitFun);
    expect(game.world.player.variant, GameVariant.fruitFun);
  });

  for (final variant in [
    GameVariant.shapeFun,
    GameVariant.candyFun,
    GameVariant.animalFun,
    GameVariant.gemFun,
    GameVariant.spaceFun,
  ]) {
    testWidgets('${variant.displayName} bootstrap reaches branded gameplay', (
      tester,
    ) async {
      await tester.pumpWidget(
        ColorfunApp(
          variant: variant,
          settings: InMemorySettingsRepository(hasSeenTutorial: true),
          progress: InMemoryProgressRepository(),
          audio: const NullAudioController(),
          haptics: const NullHaptics(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump();

      expect(find.text(variant.wordmarkFirst), findsOneWidget);
      final game =
          tester
              .widget<GameWidget<ColorSwitchGame>>(
                find.byType(GameWidget<ColorSwitchGame>),
              )
              .game!;
      game.startRun();
      await tester.pump();

      expect(game.variant, variant);
      expect(game.world.player.variant, variant);
    });
  }
}
