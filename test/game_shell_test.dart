import 'dart:math';

import 'package:colorfun/audio/audio_controller.dart';
import 'package:colorfun/app/game_variant.dart';
import 'package:colorfun/data/ad_service.dart';
import 'package:colorfun/data/progress_repository.dart';
import 'package:colorfun/data/settings_repository.dart';
import 'package:colorfun/game/color_switch_game.dart';
import 'package:colorfun/game/game_phase.dart';
import 'package:colorfun/logic/constants.dart';
import 'package:colorfun/logic/difficulty.dart';
import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Shell tests: phase machine, pause semantics, camera invariants and death.
///
/// Everything is driven through the public API with injected in-memory fakes —
/// no plugins, no assets, no real ad SDK. `game.update` is called by hand rather
/// than pumped, because the assertions are about exact frame counts.
void main() {
  const overlayNames = [
    Overlays.loading,
    Overlays.menu,
    Overlays.howTo,
    Overlays.hud,
    Overlays.pause,
    Overlays.gameOver,
    Overlays.shop,
    Overlays.settings,
  ];

  Future<ColorSwitchGame> boot(
    WidgetTester tester, {
    DifficultyDirector? director,
    FakeProgress? progress,
    bool hasSeenTutorial = true,
    GameVariant variant = GameVariant.colorFun,
  }) async {
    final game = ColorSwitchGame(
      variant: variant,
      audio: const NullAudioController(),
      progress: progress ?? FakeProgress(),
      settings: FakeSettings(hasSeenTutorial: hasSeenTutorial),
      ads: const StubAdService(),
      director: director ?? const FarAwayDirector(),
      rng: Random(20240719),
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: GameWidget<ColorSwitchGame>(
          game: game,
          overlayBuilderMap: {
            for (final name in overlayNames)
              name:
                  (BuildContext context, ColorSwitchGame game) =>
                      const SizedBox.shrink(),
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(game.world.isMounted, isTrue, reason: 'game failed to attach');
    return game;
  }

  /// Advances the simulation by [frames] fixed steps.
  void step(ColorSwitchGame game, {int frames = 1, double dt = 1 / 60}) {
    for (var i = 0; i < frames; i++) {
      game.update(dt);
    }
  }

  /// Drains the component add/remove queue without simulating.
  void settle(ColorSwitchGame game) => step(game, frames: 2, dt: 0);

  Future<ColorSwitchGame> bootPlaying(
    WidgetTester tester, {
    DifficultyDirector? director,
    FakeProgress? progress,
    GameVariant variant = GameVariant.colorFun,
  }) async {
    final game = await boot(
      tester,
      director: director,
      progress: progress,
      variant: variant,
    );
    game.finishLoading();
    game.startRun();
    settle(game);
    game.handleTap();
    return game;
  }

  group('phase machine', () {
    testWidgets('menu -> ready -> playing -> dead -> playing', (tester) async {
      final game = await boot(tester);
      expect(game.phase, GamePhase.loading);

      game.finishLoading();
      expect(game.phase, GamePhase.menu);

      game.startRun();
      settle(game);
      expect(game.phase, GamePhase.ready);
      expect(game.world.hasBoard, isTrue);

      game.handleTap();
      expect(game.phase, GamePhase.playing);

      _dropOutOfTheWorld(game);
      step(game);
      expect(game.phase, GamePhase.dead);

      game.retry();
      settle(game);
      expect(game.phase, GamePhase.ready);

      game.handleTap();
      expect(game.phase, GamePhase.playing);
    });

    testWidgets('first launch goes to how-to instead of the menu', (
      tester,
    ) async {
      final game = await boot(tester, hasSeenTutorial: false);
      game.finishLoading();
      expect(game.phase, GamePhase.howTo);
    });

    testWidgets('overlays follow the phase', (tester) async {
      final game = await boot(tester);
      expect(game.overlays.activeOverlays, contains(Overlays.loading));

      game.finishLoading();
      expect(game.overlays.activeOverlays, contains(Overlays.menu));
      expect(game.overlays.activeOverlays, isNot(contains(Overlays.loading)));

      game.toShop();
      expect(game.overlays.activeOverlays, contains(Overlays.shop));

      game.toMenu();
      game.startRun();
      settle(game);
      game.handleTap();
      game.pause();
      expect(
        game.overlays.activeOverlays,
        containsAll(<String>[Overlays.hud, Overlays.pause]),
      );
    });

    testWidgets('starting a run resets score, stars and the revive', (
      tester,
    ) async {
      final game = await bootPlaying(tester);
      game.addScore();
      game.addStar();
      expect(game.score.value, 1);
      expect(game.starsThisRun.value, starsPerPickup);

      game.retry();
      settle(game);
      expect(game.score.value, 0);
      expect(game.starsThisRun.value, 0);
      expect(game.reviveUsed.value, isFalse);
    });
  });

  group('Color Fun perfect chain', () {
    testWidgets('three perfect clears raise the multiplier', (tester) async {
      final game = await boot(tester);
      game.finishLoading();
      game.startRun();

      game.addScore(perfect: true);
      game.addScore(perfect: true);
      game.addScore(perfect: true);

      expect(game.combo.value, 3);
      expect(game.maxCombo.value, 3);
      expect(game.perfectPasses.value, 3);
      expect(game.multiplier.value, 2);
      expect(game.score.value, 4);
      expect(game.obstaclesCleared.value, 3);
    });

    testWidgets('a regular clear resets the chain', (tester) async {
      final game = await boot(tester);
      game.addScore(perfect: true);
      game.addScore(perfect: true);
      game.addScore();

      expect(game.combo.value, 0);
      expect(game.multiplier.value, 1);
      expect(game.maxCombo.value, 2);
      expect(game.score.value, 3);
    });

    test('the enhancement is scoped to Color Fun', () {
      expect(GameVariant.colorFun.config.perfectComboEnabled, isTrue);
      for (final variant in GameVariant.values.where(
        (variant) => variant != GameVariant.colorFun,
      )) {
        expect(variant.config.perfectComboEnabled, isFalse);
      }
    });
  });

  group('Fruit Fun harvest basket', () {
    testWidgets('one of every fruit fills a basket and awards a bonus', (
      tester,
    ) async {
      final game = await boot(tester, variant: GameVariant.fruitFun);

      for (var fruit = 0; fruit < ColorSwitchGame.harvestBasketSize; fruit++) {
        game.addStar(identityIndex: fruit);
      }

      expect(game.fruitsCollected.value, 4);
      expect(game.basketsCompleted.value, 1);
      expect(game.harvestMask.value, 0);
      expect(game.starsThisRun.value, 4 * starsPerPickup);
      expect(game.score.value, ColorSwitchGame.harvestBasketBonus);
    });

    testWidgets('duplicate fruit does not complete a basket', (tester) async {
      final game = await boot(tester, variant: GameVariant.fruitFun);

      game.addStar(identityIndex: 0);
      game.addStar(identityIndex: 0);
      game.addStar(identityIndex: 1);
      game.addStar(identityIndex: 2);

      expect(game.fruitsCollected.value, 4);
      expect(game.basketsCompleted.value, 0);
      expect(game.harvestMask.value, 7);
      expect(game.score.value, 0);
    });

    testWidgets('daily harvest uses a deterministic challenge', (tester) async {
      final game = await boot(tester, variant: GameVariant.fruitFun);
      game.startDailyChallenge();
      final first = game.activeDailyChallenge!;

      game.retry();

      expect(game.isDailyChallenge.value, isTrue);
      expect(game.activeDailyChallenge!.id, first.id);
      expect(game.activeDailyChallenge!.seed, first.seed);
      expect(first.targetHarvest, inInclusiveRange(10, 16));
    });

    test('the harvest module is scoped to Fruit Fun', () {
      expect(GameVariant.fruitFun.config.harvestBasketEnabled, isTrue);
      for (final variant in GameVariant.values.where(
        (variant) => variant != GameVariant.fruitFun,
      )) {
        expect(variant.config.harvestBasketEnabled, isFalse);
      }
    });
  });

  group('Shape Fun precision blueprints', () {
    testWidgets('three precision passes complete a blueprint', (tester) async {
      final game = await boot(tester, variant: GameVariant.shapeFun);

      game.addScore(precision: true);
      game.addScore(precision: true);
      game.addScore(precision: true);

      expect(game.precisionPasses.value, 3);
      expect(game.precisionChain.value, 3);
      expect(game.maxPrecisionChain.value, 3);
      expect(game.blueprintsCompleted.value, 1);
      expect(game.score.value, 8);
    });

    testWidgets('an ordinary pass resets blueprint progress', (tester) async {
      final game = await boot(tester, variant: GameVariant.shapeFun);

      game.addScore(precision: true);
      game.addScore();

      expect(game.precisionPasses.value, 1);
      expect(game.precisionChain.value, 0);
      expect(game.maxPrecisionChain.value, 1);
      expect(game.blueprintsCompleted.value, 0);
      expect(game.score.value, 3);
    });

    testWidgets('the world measures precision from jump-apex velocity', (
      tester,
    ) async {
      final game = await bootPlaying(tester, variant: GameVariant.shapeFun);
      final obstacle = game.world.obstacles.first;
      game.world.player
        ..position.x = 4
        ..position.y = obstacle.position.y - 1
        ..velocityY = 0;

      step(game);

      expect(game.precisionPasses.value, 1);
      expect(game.precisionChain.value, 1);
    });

    testWidgets('daily precision uses a deterministic target', (tester) async {
      final game = await boot(tester, variant: GameVariant.shapeFun);
      game.startDailyChallenge();

      expect(game.isDailyChallenge.value, isTrue);
      expect(
        game.activeDailyChallenge!.targetPrecision,
        inInclusiveRange(6, 10),
      );
    });

    test('the precision module is scoped to Shape Fun', () {
      expect(GameVariant.shapeFun.config.precisionPassEnabled, isTrue);
      for (final variant in GameVariant.values.where(
        (variant) => variant != GameVariant.shapeFun,
      )) {
        expect(variant.config.precisionPassEnabled, isFalse);
      }
    });
  });

  group('Candy Fun Sugar Rush', () {
    testWidgets('four candies activate three boosted clears', (tester) async {
      final game = await boot(tester, variant: GameVariant.candyFun);

      for (
        var candy = 0;
        candy < ColorSwitchGame.sugarRushChargeSize;
        candy++
      ) {
        game.addStar(identityIndex: candy);
      }

      expect(game.sugarCharge.value, 0);
      expect(game.sugarRushRemaining.value, 3);
      expect(game.sugarRushActivations.value, 1);

      for (var clear = 0; clear < ColorSwitchGame.sugarRushDuration; clear++) {
        game.addScore();
      }

      expect(game.sugarRushClears.value, 3);
      expect(game.sugarRushRemaining.value, 0);
      expect(game.score.value, 6);

      game.addScore();
      expect(game.score.value, 7);
    });

    testWidgets('candies collected during a rush do not bank another rush', (
      tester,
    ) async {
      final game = await boot(tester, variant: GameVariant.candyFun);
      for (
        var candy = 0;
        candy < ColorSwitchGame.sugarRushChargeSize;
        candy++
      ) {
        game.addStar(identityIndex: candy);
      }

      game.addStar(identityIndex: 0);
      game.addStar(identityIndex: 1);
      expect(game.sugarCharge.value, 0);

      for (var clear = 0; clear < ColorSwitchGame.sugarRushDuration; clear++) {
        game.addScore();
      }
      game.addStar(identityIndex: 2);

      expect(game.sugarCharge.value, 1);
      expect(game.sugarRushActivations.value, 1);
    });

    testWidgets('daily Sugar Rush uses a deterministic target', (tester) async {
      final game = await boot(tester, variant: GameVariant.candyFun);
      game.startDailyChallenge();

      expect(game.isDailyChallenge.value, isTrue);
      expect(
        game.activeDailyChallenge!.targetRushClears,
        inInclusiveRange(5, 9),
      );
    });

    test('the Sugar Rush module is scoped to Candy Fun', () {
      expect(GameVariant.candyFun.config.sugarRushEnabled, isTrue);
      for (final variant in GameVariant.values.where(
        (variant) => variant != GameVariant.candyFun,
      )) {
        expect(variant.config.sugarRushEnabled, isFalse);
      }
    });
  });

  group('Animal Fun Pack Shield', () {
    testWidgets('three paws activate one rescue shield', (tester) async {
      final game = await boot(tester, variant: GameVariant.animalFun);

      for (var paw = 0; paw < ColorSwitchGame.packShieldChargeSize; paw++) {
        game.addStar(identityIndex: paw);
      }

      expect(game.packShieldCharge.value, 0);
      expect(game.packShieldActive.value, isTrue);
      expect(game.packShieldsEarned.value, 1);
      expect(game.consumePackShield(), isTrue);
      expect(game.packShieldActive.value, isFalse);
      expect(game.packRescues.value, 1);
      expect(game.score.value, ColorSwitchGame.packRescueBonus);
      expect(game.consumePackShield(), isFalse);
    });

    testWidgets('paws collected while protected do not pre-charge', (
      tester,
    ) async {
      final game = await boot(tester, variant: GameVariant.animalFun);
      for (var paw = 0; paw < ColorSwitchGame.packShieldChargeSize; paw++) {
        game.addStar(identityIndex: paw);
      }

      game.addStar(identityIndex: 0);
      game.addStar(identityIndex: 1);

      expect(game.packShieldCharge.value, 0);
      expect(game.packShieldsEarned.value, 1);
    });

    testWidgets('an obstacle collision consumes the shield instead of dying', (
      tester,
    ) async {
      final game = await bootPlaying(
        tester,
        variant: GameVariant.animalFun,
        director: const ScoreDifficultyDirector(),
      );
      for (var paw = 0; paw < ColorSwitchGame.packShieldChargeSize; paw++) {
        game.addStar(identityIndex: paw);
      }
      final obstacle = game.world.obstacles.first;
      const probeAngle = .4;
      final collisionPoint = Vector2(
        obstacle.position.x + obstacle.config.radius * cos(probeAngle),
        obstacle.position.y + obstacle.config.radius * sin(probeAngle),
      );
      final mismatchedColor = List.generate(
        colorCount,
        (index) => index,
      ).firstWhere(
        (color) => obstacle.kills(collisionPoint, playerRadius, color),
      );
      game.world.player
        ..colorIndex = mismatchedColor
        ..position.setFrom(collisionPoint)
        ..velocityY = 0;

      step(game);

      expect(game.phase, GamePhase.playing);
      expect(game.packShieldActive.value, isFalse);
      expect(game.packRescues.value, 1);
      expect(game.world.obstacles, isNot(contains(obstacle)));
    });

    testWidgets('the Pack Shield does not prevent a fall', (tester) async {
      final game = await bootPlaying(tester, variant: GameVariant.animalFun);
      for (var paw = 0; paw < ColorSwitchGame.packShieldChargeSize; paw++) {
        game.addStar(identityIndex: paw);
      }

      _dropOutOfTheWorld(game);
      step(game);

      expect(game.phase, GamePhase.dead);
      expect(game.packShieldActive.value, isTrue);
      expect(game.packRescues.value, 0);
    });

    testWidgets('daily Pack Shield uses a deterministic target', (
      tester,
    ) async {
      final game = await boot(tester, variant: GameVariant.animalFun);
      game.startDailyChallenge();

      expect(game.isDailyChallenge.value, isTrue);
      expect(game.activeDailyChallenge!.targetShields, inInclusiveRange(2, 4));
    });

    test('the Pack Shield module is scoped to Animal Fun', () {
      expect(GameVariant.animalFun.config.packShieldEnabled, isTrue);
      for (final variant in GameVariant.values.where(
        (variant) => variant != GameVariant.animalFun,
      )) {
        expect(variant.config.packShieldEnabled, isFalse);
      }
    });
  });

  group('Gem Fun Crystal Forge', () {
    testWidgets('four polished clears forge a crown and award a bonus', (
      tester,
    ) async {
      final game = await boot(tester, variant: GameVariant.gemFun);

      for (var gem = 0; gem < ColorSwitchGame.crystalForgeSize; gem++) {
        game.addStar(identityIndex: gem);
        game.addScore(perfect: true);
      }

      expect(game.polishedGems.value, 4);
      expect(game.crystalCrownsForged.value, 1);
      expect(game.crystalChain.value, 0);
      expect(game.maxCrystalChain.value, 4);
      expect(
        game.score.value,
        ColorSwitchGame.crystalForgeSize + ColorSwitchGame.crystalForgeBonus,
      );
    });

    testWidgets('a clear without its diamond breaks the forge chain', (
      tester,
    ) async {
      final game = await boot(tester, variant: GameVariant.gemFun);

      game.addScore(perfect: true);
      game.addScore(perfect: true);
      game.addScore();

      expect(game.polishedGems.value, 2);
      expect(game.crystalChain.value, 0);
      expect(game.maxCrystalChain.value, 2);
      expect(game.crystalCrownsForged.value, 0);
      expect(game.score.value, 3);
    });

    testWidgets('daily Crystal Forge uses a deterministic target', (
      tester,
    ) async {
      final game = await boot(tester, variant: GameVariant.gemFun);
      game.startDailyChallenge();

      expect(game.isDailyChallenge.value, isTrue);
      expect(game.activeDailyChallenge!.targetCrowns, inInclusiveRange(2, 4));
    });

    test('the Crystal Forge module is scoped to Gem Fun', () {
      expect(GameVariant.gemFun.config.crystalForgeEnabled, isTrue);
      for (final variant in GameVariant.values.where(
        (variant) => variant != GameVariant.gemFun,
      )) {
        expect(variant.config.crystalForgeEnabled, isFalse);
      }
    });
  });

  group('Space Fun Orbit Cadence', () {
    testWidgets('three descending jumps complete an orbit and award a bonus', (
      tester,
    ) async {
      final game = await boot(tester, variant: GameVariant.spaceFun);
      game.startRun();
      game.handleTap();

      expect(game.gravityAssists.value, 0, reason: 'launch is not an assist');
      for (
        var assist = 0;
        assist < ColorSwitchGame.orbitCadenceSize;
        assist++
      ) {
        game.world.player.velocityY = 1;
        game.handleTap();
      }

      expect(game.gravityAssists.value, 3);
      expect(game.orbitsCompleted.value, 1);
      expect(game.orbitCadence.value, 0);
      expect(game.maxOrbitCadence.value, 3);
      expect(game.score.value, ColorSwitchGame.orbitBonus);
    });

    testWidgets('an early jump breaks the current cadence', (tester) async {
      final game = await boot(tester, variant: GameVariant.spaceFun);
      game.startRun();
      game.handleTap();

      game.world.player.velocityY = 1;
      game.handleTap();
      game.world.player.velocityY = -1;
      game.handleTap();

      expect(game.gravityAssists.value, 1);
      expect(game.orbitCadence.value, 0);
      expect(game.maxOrbitCadence.value, 1);
      expect(game.orbitsCompleted.value, 0);
    });

    testWidgets('daily Orbit Cadence uses a deterministic target', (
      tester,
    ) async {
      final game = await boot(tester, variant: GameVariant.spaceFun);
      game.startDailyChallenge();

      expect(game.isDailyChallenge.value, isTrue);
      expect(game.activeDailyChallenge!.targetOrbits, inInclusiveRange(2, 4));
    });

    test('the Orbit Cadence module is scoped to Space Fun', () {
      expect(GameVariant.spaceFun.config.orbitCadenceEnabled, isTrue);
      for (final variant in GameVariant.values.where(
        (variant) => variant != GameVariant.spaceFun,
      )) {
        expect(variant.config.orbitCadenceEnabled, isFalse);
      }
    });
  });

  group('pause', () {
    testWidgets('update does nothing at all while paused', (tester) async {
      final game = await bootPlaying(tester);
      step(game, frames: 20);

      final y = game.world.player.position.y;
      final velocity = game.world.player.velocityY;
      final cameraY = game.world.cameraY;

      game.pause();
      expect(game.phase, GamePhase.paused);
      step(game, frames: 60, dt: 1 / 30);

      expect(game.world.player.position.y, y);
      expect(game.world.player.velocityY, velocity);
      expect(game.world.cameraY, cameraY);

      game.resume();
      step(game);
      expect(game.world.player.position.y, isNot(y));
    });

    testWidgets('pause is a no-op outside playing', (tester) async {
      final game = await boot(tester);
      game.finishLoading();
      game.pause();
      expect(game.phase, GamePhase.menu);
    });
  });

  group('camera', () {
    testWidgets('rises with the player and never descends', (tester) async {
      final game = await bootPlaying(tester);
      final samples = <double>[];

      for (var i = 0; i < 240; i++) {
        if (i % 20 == 0) {
          game.world.player.jump();
        }
        step(game);
        samples.add(game.world.cameraY);
      }

      expect(game.phase, GamePhase.playing, reason: 'the run should survive');
      for (var i = 1; i < samples.length; i++) {
        expect(
          samples[i],
          lessThanOrEqualTo(samples[i - 1]),
          reason: 'camera descended at frame $i',
        );
      }
      expect(samples.last, lessThan(samples.first));
    });

    testWidgets('camera holds still when the player falls back down', (
      tester,
    ) async {
      final game = await bootPlaying(tester);
      for (var i = 0; i < 120; i++) {
        if (i % 20 == 0) {
          game.world.player.jump();
        }
        step(game);
      }
      final peak = game.world.cameraY;
      expect(peak, lessThan(0));

      // Well inside the death margin, so only the camera rule is under test.
      game.world.player.position.y += gameHeight * 0.3;
      game.world.player.velocityY = 0;
      step(game, frames: 5);

      expect(game.world.cameraY, peak);
      expect(game.phase, GamePhase.playing);
    });

    testWidgets('fixed resolution letterboxes on any aspect ratio', (
      tester,
    ) async {
      addTearDown(tester.view.reset);

      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 1200); // taller than 1:2
      final game = await boot(tester);
      expect(game.size, Vector2(gameWidth, gameHeight));
      var viewport = game.camera.viewport.size;
      expect(viewport.x / viewport.y, closeTo(gameWidth / gameHeight, 1e-6));
      expect(viewport.x, closeTo(400, 1e-6));

      tester.view.physicalSize = const Size(900, 800); // much shorter than 1:2
      await tester.pump();
      expect(game.size, Vector2(gameWidth, gameHeight));
      viewport = game.camera.viewport.size;
      expect(viewport.x / viewport.y, closeTo(gameWidth / gameHeight, 1e-6));
      expect(viewport.y, closeTo(800, 1e-6));
    });
  });

  group('spawning', () {
    testWidgets('scores once per obstacle and culls the ones left behind', (
      tester,
    ) async {
      final game = await bootPlaying(
        tester,
        director: const ScoreDifficultyDirector(),
      );
      // Off the obstacle column entirely, so this test is about the spawn /
      // score / cull window and never about collision.
      game.world.player.position.x = 4;

      final spawnedAtStart = game.world.obstacles.length;
      expect(spawnedAtStart, greaterThan(1), reason: 'board built ahead');

      var peakAlive = spawnedAtStart;
      for (var i = 0; i < 400; i++) {
        game.world.player
          ..velocityY = 0
          ..position.y -= 20;
        step(game);
        peakAlive = max(peakAlive, game.world.obstacles.length);
      }

      expect(game.phase, GamePhase.playing);
      expect(game.score.value, greaterThan(10));
      // Culling keeps the live set bounded no matter how far the run goes.
      expect(peakAlive, lessThan(12));
      for (final obstacle in game.world.obstacles) {
        expect(
          obstacle.position.y,
          lessThan(game.world.cameraY + gameHeight),
          reason: 'obstacle survived far below the camera',
        );
      }
    });
  });

  group('death', () {
    testWidgets('falling the death margin below the camera ends the run', (
      tester,
    ) async {
      final game = await bootPlaying(tester);
      final cameraTop = game.world.cameraY - gameHeight / 2;

      game.world.player.position.y = cameraTop + fallDeathMargin - 40;
      game.world.player.velocityY = 0;
      step(game);
      expect(game.phase, GamePhase.playing, reason: 'still on screen');

      game.world.player.position.y = cameraTop + fallDeathMargin + 1;
      step(game);
      expect(game.phase, GamePhase.dead);
    });

    testWidgets('death banks the score and the stars once', (tester) async {
      final progress = FakeProgress();
      final game = await bootPlaying(tester, progress: progress);
      game.addScore();
      game.addScore();
      game.addStar();

      _dropOutOfTheWorld(game);
      step(game);
      step(game); // a second frame must not bank a second time
      await tester.pump();

      expect(game.phase, GamePhase.dead);
      expect(progress.bestScore, 2);
      expect(progress.stars, starsPerPickup);
      expect(progress.submitCount, 1);
      expect(game.isNewBest.value, isTrue);
    });

    testWidgets('revive is granted once per run', (tester) async {
      final game = await bootPlaying(tester);
      _dropOutOfTheWorld(game);
      step(game);
      expect(game.phase, GamePhase.dead);

      expect(await game.revive(), isTrue);
      expect(game.phase, GamePhase.playing);
      expect(game.reviveUsed.value, isTrue);

      _dropOutOfTheWorld(game);
      step(game);
      expect(game.phase, GamePhase.dead);
      expect(await game.revive(), isFalse);
      expect(game.phase, GamePhase.dead);
    });
  });
}

void _dropOutOfTheWorld(ColorSwitchGame game) {
  game.world.player.position.y =
      game.world.cameraY - gameHeight / 2 + fallDeathMargin + 10;
}

/// Spawns a single obstacle a hundred screens up, so tests that are about the
/// camera or the fall-death rule are never perturbed by a collision.
class FarAwayDirector implements DifficultyDirector {
  const FarAwayDirector();

  @override
  SpawnConfig next(int score, Random rng) => const SpawnConfig(
    kind: ObstacleKind.circleRing,
    gapAbovePrevious: 100000,
    rotationSpeed: baseRotationSpeed,
    segments: baseSegmentCount,
    radius: baseObstacleRadius,
  );
}

class FakeProgress implements ProgressRepository {
  int _best = 0;
  int _stars = 0;
  final Set<String> _owned = {'classic'};
  String _equipped = 'classic';

  /// How many times the run was banked — guards against double-crediting.
  int submitCount = 0;

  @override
  Future<void> load() async {}

  @override
  int get bestScore => _best;

  @override
  Future<bool> submitScore(int score) async {
    submitCount++;
    if (score > _best) {
      _best = score;
      return true;
    }
    return false;
  }

  @override
  int get stars => _stars;

  @override
  Future<void> addStars(int amount) async => _stars += amount;

  @override
  Future<bool> spendStars(int amount) async {
    if (amount > _stars) {
      return false;
    }
    _stars -= amount;
    return true;
  }

  @override
  Set<String> get ownedSkins => _owned;

  @override
  Future<void> unlockSkin(String id) async => _owned.add(id);

  @override
  String get equippedSkin => _equipped;

  @override
  Future<void> equipSkin(String id) async => _equipped = id;

  @override
  Future<void> resetAll() async {
    _best = 0;
    _stars = 0;
    _owned
      ..clear()
      ..add('classic');
    _equipped = 'classic';
  }
}

class FakeSettings implements SettingsRepository {
  FakeSettings({this.hasSeenTutorial = true});

  @override
  bool music = true;

  @override
  bool sfx = true;

  @override
  bool haptics = true;

  @override
  bool colorSymbols = false;

  @override
  bool hasSeenTutorial;

  @override
  Future<void> load() async {}

  @override
  Future<void> setMusic(bool value) async => music = value;

  @override
  Future<void> setSfx(bool value) async => sfx = value;

  @override
  Future<void> setHaptics(bool value) async => haptics = value;

  @override
  Future<void> setColorSymbols(bool value) async => colorSymbols = value;

  @override
  Future<void> markTutorialSeen() async => hasSeenTutorial = true;
}
