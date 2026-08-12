import 'dart:math';

import 'package:colorfun/app/theme.dart';
import 'package:colorfun/app/game_variant.dart';
import 'package:colorfun/audio/audio_controller.dart';
import 'package:colorfun/data/ad_service.dart';
import 'package:colorfun/data/in_memory_repositories.dart';
import 'package:colorfun/data/skins.dart';
import 'package:colorfun/game/color_switch_game.dart';
import 'package:colorfun/game/game_phase.dart';
import 'package:colorfun/logic/constants.dart';
import 'package:colorfun/logic/difficulty.dart';
import 'package:colorfun/ui/overlays/overlays.dart';
import 'package:colorfun/ui/widgets/widgets.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The eight screens, driven the way a player drives them.
///
/// The headline test is [_overlayCoverage]: `_syncOverlays` deliberately guards
/// against unregistered keys rather than asserting, so forgetting one leaves the
/// game in a phase with a blank screen and no error anywhere. Nothing but a test
/// can catch that.
void main() {
  late InMemoryProgressRepository progress;
  late InMemorySettingsRepository settings;

  setUp(() {
    progress = InMemoryProgressRepository();
    settings = InMemorySettingsRepository(hasSeenTutorial: true);
  });

  /// Advances animations by hand.
  ///
  /// [WidgetTester.pumpAndSettle] can never return here: a mounted GameWidget
  /// schedules a frame every tick, so the tree is never quiescent. A single
  /// large pump is not enough either — scroll physics need real frames — so
  /// this walks the clock forward a frame at a time.
  Future<void> settle(
    WidgetTester tester, {
    int frames = 24,
    Duration step = const Duration(milliseconds: 40),
  }) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(step);
    }
  }

  /// Boots the app and, by default, lets the loading screen finish on its own.
  ///
  /// Skipping past it with `finishLoading` leaves its minimum-display timer
  /// pending, which the test binding rightly reports as a leak — so every test
  /// that is not *about* loading waits it out here instead.
  Future<ColorSwitchGame> boot(
    WidgetTester tester, {
    AdService ads = const StubAdService(),
    bool advancePastLoading = true,
    GameVariant variant = GameVariant.colorFun,
  }) async {
    final game = ColorSwitchGame(
      variant: variant,
      audio: const NullAudioController(),
      progress: progress,
      settings: settings,
      ads: ads,
      director: const _FarAwayDirector(),
      rng: Random(20240719),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: GameWidget<ColorSwitchGame>(
            game: game,
            overlayBuilderMap: buildOverlayMap(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    if (advancePastLoading) {
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump();
    }
    return game;
  }

  group('registration', () {
    testWidgets('every overlay the game can ask for is registered', (
      tester,
    ) async {
      final game = await boot(tester);
      for (final key in allOverlayKeys) {
        expect(
          game.overlays.registeredOverlays,
          contains(key),
          reason: '"$key" is missing from buildOverlayMap',
        );
      }
    });

    testWidgets('every phase actually puts something on screen', (
      tester,
    ) async {
      final game = await boot(tester);
      for (final phase in GamePhase.values) {
        // Phases that show a board need one, so build it first.
        if (phase.showsBoard) {
          game.startRun();
          await tester.pump();
        }
        _enter(game, phase);
        await tester.pump();
        await tester.pump();
        expect(
          game.overlays.activeOverlays,
          isNotEmpty,
          reason: '$phase renders nothing',
        );
      }
    });
  });

  group('loading', () {
    testWidgets('advances to the menu on its own', (tester) async {
      final game = await boot(tester, advancePastLoading: false);
      expect(game.phase, GamePhase.loading);
      expect(find.text('COLORFUN'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump();
      expect(game.phase, GamePhase.menu);
    });

    testWidgets('a first launch lands on the tutorial instead', (tester) async {
      settings = InMemorySettingsRepository(hasSeenTutorial: false);
      final game = await boot(tester, advancePastLoading: false);
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump();
      expect(game.phase, GamePhase.howTo);
      // Arriving is enough; it must not reopen itself next launch.
      expect(settings.hasSeenTutorial, isTrue);
    });
  });

  group('menu', () {
    for (final variant in GameVariant.values) {
      testWidgets('${variant.displayName} has its own menu hero and tagline', (
        tester,
      ) async {
        final game = await boot(tester, variant: variant);

        final hero = tester.widget<VariantMenuHero>(
          find.byType(VariantMenuHero),
        );
        expect(hero.variant, variant);
        expect(find.text(variant.wordmarkFirst), findsOneWidget);
        expect(find.textContaining('TAP PLAY'), findsOneWidget);
        expect(game.phase, GamePhase.menu);
      });
    }

    testWidgets('the menu remains usable on a narrow phone', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await boot(tester, variant: GameVariant.spaceFun);
      expect(tester.takeException(), isNull);
      expect(find.text('PLAY'), findsOneWidget);
      expect(find.bySemanticsLabel('Settings'), findsOneWidget);
    });

    testWidgets('PLAY starts a run', (tester) async {
      final game = await boot(tester);
      game.finishLoading();
      await tester.pump();

      expect(find.text('TAP PLAY TO BEGIN'), findsOneWidget);
      await tester.tap(find.text('PLAY'));
      await tester.pump();
      await tester.pump();
      expect(game.phase, GamePhase.ready);
    });

    testWidgets('shows a best score once there is one', (tester) async {
      await progress.submitScore(42);
      final game = await boot(tester);
      game.finishLoading();
      await tester.pump();
      expect(find.text('BEST'), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
    });

    testWidgets('Fruit Fun starts the daily harvest from the menu', (
      tester,
    ) async {
      final game = await boot(tester, variant: GameVariant.fruitFun);
      game.finishLoading();
      await tester.pump();

      expect(find.text('DAILY CHALLENGE'), findsOneWidget);
      await tester.tap(find.text('DAILY CHALLENGE'));
      await tester.pump();

      expect(game.phase, GamePhase.ready);
      expect(game.isDailyChallenge.value, isTrue);
      expect(find.textContaining('0/'), findsOneWidget);
    });

    testWidgets('Shape Fun starts the daily precision course', (tester) async {
      final game = await boot(tester, variant: GameVariant.shapeFun);
      game.finishLoading();
      await tester.pump();

      await tester.tap(find.text('DAILY CHALLENGE'));
      await tester.pump();

      expect(game.phase, GamePhase.ready);
      expect(game.isDailyChallenge.value, isTrue);
      expect(find.textContaining('PRECISE'), findsOneWidget);
    });

    testWidgets('Candy Fun starts the daily Sugar Rush course', (tester) async {
      final game = await boot(tester, variant: GameVariant.candyFun);
      game.finishLoading();
      await tester.pump();

      await tester.tap(find.text('DAILY CHALLENGE'));
      await tester.pump();

      expect(game.phase, GamePhase.ready);
      expect(game.isDailyChallenge.value, isTrue);
      expect(find.textContaining('RUSH CLEARS'), findsOneWidget);
    });

    testWidgets('Animal Fun starts the daily Pack Shield course', (
      tester,
    ) async {
      final game = await boot(tester, variant: GameVariant.animalFun);
      game.finishLoading();
      await tester.pump();

      await tester.tap(find.text('DAILY CHALLENGE'));
      await tester.pump();

      expect(game.phase, GamePhase.ready);
      expect(game.isDailyChallenge.value, isTrue);
      expect(find.textContaining('SHIELDS'), findsOneWidget);
    });

    testWidgets('Gem Fun starts the daily Crystal Forge course', (
      tester,
    ) async {
      final game = await boot(tester, variant: GameVariant.gemFun);
      game.finishLoading();
      await tester.pump();

      await tester.tap(find.text('DAILY CHALLENGE'));
      await tester.pump();

      expect(game.phase, GamePhase.ready);
      expect(game.isDailyChallenge.value, isTrue);
      expect(find.textContaining('CROWNS'), findsOneWidget);
    });

    testWidgets('Space Fun starts the daily Orbit Cadence mission', (
      tester,
    ) async {
      final game = await boot(tester, variant: GameVariant.spaceFun);
      game.finishLoading();
      await tester.pump();

      await tester.tap(find.text('DAILY CHALLENGE'));
      await tester.pump();

      expect(game.phase, GamePhase.ready);
      expect(game.isDailyChallenge.value, isTrue);
      expect(find.textContaining('ORBITS'), findsOneWidget);
    });

    testWidgets('reaches the shop, settings and the tutorial', (tester) async {
      final game = await boot(tester);
      game.finishLoading();
      await tester.pump();

      await tester.tap(find.bySemanticsLabel('Shop'));
      await tester.pump();
      expect(game.phase, GamePhase.shop);

      await tester.tap(find.bySemanticsLabel('Back to menu'));
      await tester.pump();
      expect(game.phase, GamePhase.menu);

      await tester.tap(find.bySemanticsLabel('Settings'));
      await tester.pump();
      expect(game.phase, GamePhase.settings);

      await tester.tap(find.bySemanticsLabel('Back to menu'));
      await tester.pump();
      expect(game.phase, GamePhase.menu);

      await tester.tap(find.bySemanticsLabel('How to play'));
      await tester.pump();
      expect(game.phase, GamePhase.howTo);
    });
  });

  group('hud', () {
    testWidgets('prompts for the first tap, then shows the score', (
      tester,
    ) async {
      final game = await boot(tester);
      game.finishLoading();
      game.startRun();
      await tester.pump();
      expect(find.text('TAP TO START'), findsOneWidget);

      game.handleTap();
      game.addScore();
      await tester.pump();
      expect(find.text('1'), findsWidgets);
      // Settles the score pop before the test tears the tree down.
      await settle(tester);
    });

    testWidgets('taps fall through the HUD to the game', (tester) async {
      // The HUD is a full-screen Stack sitting on top of the GameWidget. If any
      // of it absorbed pointer events, the game would have no input at all in
      // the region it covers — and the region it covers is the whole screen.
      final game = await boot(tester);
      game.startRun();
      await tester.pump();
      expect(game.phase, GamePhase.ready);

      await tester.tapAt(
        tester.getCenter(find.byType(GameWidget<ColorSwitchGame>)),
      );
      await tester.pump();
      expect(game.phase, GamePhase.playing);

      final velocity = game.world.player.velocityY;
      expect(velocity, lessThan(0), reason: 'the first tap should jump');

      // And again up in the top strip, where the score and the star chip are.
      game.world.player.velocityY = 0;
      final screen = tester.getRect(find.byType(GameWidget<ColorSwitchGame>));
      await tester.tapAt(Offset(screen.center.dx, screen.top + 60));
      await tester.pump();
      expect(game.world.player.velocityY, lessThan(0));
    });

    testWidgets('the pause button is live only while playing', (tester) async {
      final game = await boot(tester);
      game.startRun();
      await tester.pump();

      IconActionButton pauseButton() => tester.widget<IconActionButton>(
        find.widgetWithIcon(IconActionButton, Icons.pause_rounded),
      );

      // Present but inert before the first tap. Asserted on the widget rather
      // than by tapping it, because a tap anywhere in `ready` is the gesture
      // that *starts* the run — the button being disabled is the whole point.
      expect(pauseButton().onPressed, isNull);

      game.handleTap();
      await tester.pump();
      expect(pauseButton().onPressed, isNotNull);

      await tester.tap(find.byIcon(Icons.pause_rounded));
      await tester.pump();
      expect(game.phase, GamePhase.paused);
    });
  });

  group('pause', () {
    Future<ColorSwitchGame> bootPaused(WidgetTester tester) async {
      final game = await boot(tester);
      game.finishLoading();
      game.startRun();
      await tester.pump();
      game.handleTap();
      game.pause();
      await tester.pump();
      return game;
    }

    testWidgets('resume, restart and menu all lead somewhere', (tester) async {
      var game = await bootPaused(tester);
      await tester.tap(find.text('RESUME'));
      await tester.pump();
      expect(game.phase, GamePhase.playing);

      game.pause();
      await tester.pump();
      await tester.tap(find.text('RESTART'));
      await tester.pump();
      await tester.pump();
      expect(game.phase, GamePhase.ready);

      game = await bootPaused(tester);
      await tester.tap(find.text('MENU'));
      await tester.pump();
      expect(game.phase, GamePhase.menu);
    });

    testWidgets('the quick toggles write through to settings', (tester) async {
      await bootPaused(tester);
      expect(settings.music, isTrue);

      await tester.tap(find.text('Music'));
      await tester.pump();
      expect(settings.music, isFalse);

      await tester.tap(find.text('Sound effects'));
      await tester.pump();
      expect(settings.sfx, isFalse);
    });
  });

  group('game over', () {
    Future<ColorSwitchGame> bootDead(
      WidgetTester tester, {
      AdService ads = const StubAdService(),
    }) async {
      final game = await boot(tester, ads: ads);
      game.finishLoading();
      game.startRun();
      await tester.pump();
      game.handleTap();
      game.addScore();
      game.addScore();
      game.addStar();
      game.reportDeath();
      await tester.pump();
      return game;
    }

    testWidgets('tallies the run and flags a new best', (tester) async {
      await bootDead(tester);
      await settle(tester);
      expect(find.text('NEW BEST'), findsOneWidget);
      expect(find.text('2'), findsWidgets);
      expect(find.text('+1 this run'), findsOneWidget);
    });

    testWidgets('Fruit Fun reports harvest statistics', (tester) async {
      final game = await boot(tester, variant: GameVariant.fruitFun);
      game.startRun();
      await tester.pump();
      game.handleTap();
      for (var fruit = 0; fruit < 4; fruit++) {
        game.addStar(identityIndex: fruit);
      }
      game.reportDeath();
      await settle(tester);

      expect(find.text('FRUIT'), findsOneWidget);
      expect(find.text('BASKETS'), findsOneWidget);
      expect(find.text('BONUS'), findsOneWidget);
    });

    testWidgets('Shape Fun reports precision statistics', (tester) async {
      final game = await boot(tester, variant: GameVariant.shapeFun);
      game.startRun();
      await tester.pump();
      game.handleTap();
      for (var pass = 0; pass < 3; pass++) {
        game.addScore(precision: true);
      }
      game.reportDeath();
      await settle(tester);

      expect(find.text('PRECISE'), findsOneWidget);
      expect(find.text('BLUEPRINTS'), findsOneWidget);
      expect(find.text('BEST CHAIN'), findsOneWidget);
    });

    testWidgets('Candy Fun reports Sugar Rush statistics', (tester) async {
      final game = await boot(tester, variant: GameVariant.candyFun);
      game.startRun();
      await tester.pump();
      game.handleTap();
      for (var candy = 0; candy < 4; candy++) {
        game.addStar(identityIndex: candy);
      }
      game.addScore();
      game.reportDeath();
      await settle(tester);

      expect(find.text('RUSHES'), findsOneWidget);
      expect(find.text('RUSH CLEARS'), findsOneWidget);
      expect(find.text('BONUS'), findsOneWidget);
    });

    testWidgets('Animal Fun reports Pack Shield statistics', (tester) async {
      final game = await boot(tester, variant: GameVariant.animalFun);
      game.startRun();
      await tester.pump();
      game.handleTap();
      for (var paw = 0; paw < 3; paw++) {
        game.addStar(identityIndex: paw);
      }
      game.consumePackShield();
      game.reportDeath();
      await settle(tester);

      expect(find.text('SHIELDS'), findsOneWidget);
      expect(find.text('RESCUES'), findsOneWidget);
      expect(find.text('BONUS'), findsOneWidget);
    });

    testWidgets('Gem Fun reports Crystal Forge statistics', (tester) async {
      final game = await boot(tester, variant: GameVariant.gemFun);
      game.startRun();
      await tester.pump();
      game.handleTap();
      for (var gem = 0; gem < 4; gem++) {
        game.addStar(identityIndex: gem);
        game.addScore(perfect: true);
      }
      game.reportDeath();
      await settle(tester);

      expect(find.text('POLISHED'), findsOneWidget);
      expect(find.text('CROWNS'), findsOneWidget);
      expect(find.text('BONUS'), findsOneWidget);
    });

    testWidgets('Space Fun reports Orbit Cadence statistics', (tester) async {
      final game = await boot(tester, variant: GameVariant.spaceFun);
      game.startRun();
      await tester.pump();
      game.handleTap();
      for (var assist = 0; assist < 3; assist++) {
        game.world.player.velocityY = 1;
        game.handleTap();
      }
      game.reportDeath();
      await settle(tester);

      expect(find.text('ASSISTS'), findsOneWidget);
      expect(find.text('ORBITS'), findsOneWidget);
      expect(find.text('BONUS'), findsOneWidget);
    });

    testWidgets('shows the previous best when the run did not beat it', (
      tester,
    ) async {
      await progress.submitScore(99);
      await bootDead(tester);
      await settle(tester);
      expect(find.text('NEW BEST'), findsNothing);
      expect(find.text('BEST 99'), findsOneWidget);
    });

    testWidgets('RETRY is one tap back into a run', (tester) async {
      final game = await bootDead(tester);
      await settle(tester);
      await tester.tap(find.text('RETRY'));
      await tester.pump();
      await tester.pump();
      expect(game.phase, GamePhase.ready);
      expect(game.score.value, 0);
    });

    testWidgets('revive is offered once and then gone', (tester) async {
      final game = await bootDead(tester);
      await settle(tester);
      expect(find.text('REVIVE'), findsOneWidget);

      await tester.tap(find.text('REVIVE'));
      await settle(tester);
      expect(game.phase, GamePhase.playing);
      expect(game.reviveUsed.value, isTrue);

      game.reportDeath();
      await settle(tester);
      expect(find.text('REVIVE'), findsNothing);
      expect(find.text('RETRY'), findsOneWidget);
    });

    testWidgets('no revive button when no ad is ready', (tester) async {
      await bootDead(tester, ads: const _NoAds());
      await settle(tester);
      expect(find.text('REVIVE'), findsNothing);
    });
  });

  group('shop', () {
    Future<ColorSwitchGame> bootShop(WidgetTester tester) async {
      final game = await boot(tester);
      game.finishLoading();
      game.toShop();
      await tester.pump();
      return game;
    }

    testWidgets('an unaffordable skin cannot be bought', (tester) async {
      await bootShop(tester);
      final ember = skinCatalog.firstWhere((s) => s.id == 'ember');

      await tester.tap(find.text('Neon ${ember.name}'));
      await tester.pump();

      expect(progress.ownedSkins.contains(ember.id), isFalse);
      expect(progress.equippedSkin, defaultSkin.id);
    });

    testWidgets('buying spends the stars and equips in one tap', (
      tester,
    ) async {
      await progress.addStars(500);
      await bootShop(tester);
      final ember = skinCatalog.firstWhere((s) => s.id == 'ember');

      await tester.tap(find.text('Neon ${ember.name}'));
      await settle(tester);

      expect(progress.ownedSkins, contains(ember.id));
      expect(progress.equippedSkin, ember.id);
      expect(progress.stars, 500 - ember.price);
      expect(find.text('EQUIPPED'), findsOneWidget);
    });

    testWidgets('an owned skin re-equips without charging again', (
      tester,
    ) async {
      await progress.addStars(500);
      await progress.unlockSkin('ember');
      await bootShop(tester);

      await tester.tap(find.text('Neon Ember'));
      await settle(tester);
      expect(progress.stars, 500);
      expect(progress.equippedSkin, 'ember');
    });

    testWidgets('the default skin is owned from the first launch', (
      tester,
    ) async {
      await bootShop(tester);
      expect(find.text('EQUIPPED'), findsOneWidget);
      expect(find.text('TAP TO WEAR'), findsNothing);
    });
  });

  group('settings', () {
    Future<ColorSwitchGame> bootSettings(WidgetTester tester) async {
      final game = await boot(tester);
      game.finishLoading();
      game.toSettings();
      await tester.pump();
      return game;
    }

    testWidgets('all three toggles persist', (tester) async {
      await bootSettings(tester);
      for (final label in ['Music', 'Sound effects', 'Haptics']) {
        await tester.tap(find.text(label));
        await tester.pump();
      }
      expect(settings.music, isFalse);
      expect(settings.sfx, isFalse);
      expect(settings.haptics, isFalse);
    });

    testWidgets('reset asks first, and cancelling changes nothing', (
      tester,
    ) async {
      await progress.addStars(300);
      await progress.submitScore(17);
      await bootSettings(tester);

      await tester.tap(find.text('RESET PROGRESS'));
      await settle(tester);
      expect(find.text('ERASE'), findsOneWidget);

      await tester.tap(find.text('CANCEL'));
      await settle(tester);
      expect(progress.stars, 300);
      expect(progress.bestScore, 17);
    });

    testWidgets('confirming erases progress but leaves settings alone', (
      tester,
    ) async {
      await progress.addStars(300);
      await progress.submitScore(17);
      await progress.unlockSkin('ember');
      await settings.setMusic(false);
      await bootSettings(tester);

      await tester.tap(find.text('RESET PROGRESS'));
      await settle(tester);
      await tester.tap(find.text('ERASE'));
      await settle(tester);

      expect(progress.stars, 0);
      expect(progress.bestScore, 0);
      expect(progress.ownedSkins, {defaultSkin.id});
      // A player wiping their score is not asking to have their audio
      // preferences reset.
      expect(settings.music, isFalse);
    });

    testWidgets('reaches the tutorial', (tester) async {
      final game = await bootSettings(tester);
      await tester.tap(find.text('HOW TO PLAY'));
      await tester.pump();
      expect(game.phase, GamePhase.howTo);
    });
  });

  group('how to play', () {
    testWidgets('pages through the cards and then plays', (tester) async {
      final game = await boot(tester);
      game.finishLoading();
      game.toHowTo();
      await tester.pump();

      expect(find.text('TAP TO JUMP'), findsOneWidget);
      await tester.tap(find.text('NEXT'));
      await settle(tester);
      expect(find.text('MATCH THE COLOUR'), findsOneWidget);

      await tester.tap(find.text('NEXT'));
      await settle(tester);
      expect(find.text('TAKE THE SWITCHER'), findsOneWidget);

      await tester.tap(find.text('PLAY'));
      await tester.pump();
      await tester.pump();
      expect(game.phase, GamePhase.ready);
    });

    testWidgets('backs out to the menu', (tester) async {
      final game = await boot(tester);
      game.finishLoading();
      game.toHowTo();
      await tester.pump();
      await tester.tap(find.text('Back to menu'));
      await tester.pump();
      expect(game.phase, GamePhase.menu);
    });
  });

  group('engagement progression', () {
    testWidgets('mode picker exposes locked modes and starts Classic', (
      tester,
    ) async {
      final game = await boot(tester);
      game.toModeSelect();
      await tester.pump();

      expect(find.text('CHOOSE A MODE'), findsOneWidget);
      expect(find.text('Classic'), findsOneWidget);
      expect(find.text('Unlocks at level 3'), findsOneWidget);
      await tester.tap(find.text('Classic'));
      await tester.pump();
      expect(game.phase, GamePhase.ready);
    });

    testWidgets('progress hub shows journey, collection and missions', (
      tester,
    ) async {
      final game = await boot(tester);
      game.toProgression();
      await tester.pump();

      expect(find.text('Color Fun · JOURNEY'), findsOneWidget);
      expect(find.text('COLLECTION'), findsOneWidget);
      expect(find.text('DAILY MISSIONS'), findsOneWidget);
    });
  });

  group('responsive overlays', () {
    void setWindow(WidgetTester tester, Size size) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    testWidgets('mode picker uses a two-column grid on tablets', (
      tester,
    ) async {
      setWindow(tester, const Size(800, 1100));
      final game = await boot(tester);
      game.toModeSelect();
      await tester.pump();

      expect(find.byKey(const ValueKey('mode-select-grid')), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Classic')).dy,
        tester.getTopLeft(find.text('Sprint')).dy,
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('mode-select-panel'))).width,
        greaterThan(420),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('progress hub expands its collection and detail columns', (
      tester,
    ) async {
      setWindow(tester, const Size(1280, 900));
      final game = await boot(tester);
      game.toProgression();
      await tester.pump();

      final panel = find.byKey(const ValueKey('progression-panel'));
      final grid = tester.widget<GridView>(
        find.descendant(of: panel, matching: find.byType(GridView)).first,
      );
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 8);
      expect(tester.getSize(panel).width, greaterThan(760));
      expect(
        tester.getTopLeft(find.text('DAILY MISSIONS')).dx,
        lessThan(tester.getTopLeft(find.text('ACHIEVEMENTS')).dx),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('settings separate preferences from actions on tablets', (
      tester,
    ) async {
      setWindow(tester, const Size(800, 1000));
      final game = await boot(tester);
      game.toSettings();
      await tester.pump();

      expect(
        find.byKey(const ValueKey('settings-wide-content')),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(find.text('Music')).dx,
        lessThan(tester.getTopLeft(find.text('HOW TO PLAY')).dx),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('game over keeps its tally and actions side by side', (
      tester,
    ) async {
      setWindow(tester, const Size(1280, 900));
      final game = await boot(tester);
      game.startRun();
      await tester.pump();
      game.handleTap();
      game.addScore();
      game.reportDeath();
      await tester.pump();

      expect(
        find.byKey(const ValueKey('game-over-wide-content')),
        findsOneWidget,
      );
      expect(
        tester.getCenter(find.text('NEW BEST')).dx,
        lessThan(tester.getCenter(find.text('RETRY')).dx),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('game-over-panel'))).width,
        greaterThan(420),
      );
      expect(tester.takeException(), isNull);
    });
  });
}

/// Drives [game] into [phase] through its public API.
void _enter(ColorSwitchGame game, GamePhase phase) {
  switch (phase) {
    case GamePhase.loading:
      break;
    case GamePhase.menu:
      game.toMenu();
    case GamePhase.howTo:
      game.toHowTo();
    case GamePhase.ready:
      game.startRun();
    case GamePhase.playing:
      game.startRun();
      game.handleTap();
    case GamePhase.paused:
      game.startRun();
      game.handleTap();
      game.pause();
    case GamePhase.dead:
      game.startRun();
      game.handleTap();
      game.reportDeath();
    case GamePhase.shop:
      game.toShop();
    case GamePhase.settings:
      game.toSettings();
    case GamePhase.progression:
      game.toProgression();
    case GamePhase.modeSelect:
      game.toModeSelect();
  }
}

/// One obstacle a hundred screens up, so no overlay test can be perturbed by a
/// collision it did not ask for.
class _FarAwayDirector implements DifficultyDirector {
  const _FarAwayDirector();

  @override
  SpawnConfig next(int score, Random rng) => const SpawnConfig(
    kind: ObstacleKind.circleRing,
    gapAbovePrevious: 100000,
    rotationSpeed: baseRotationSpeed,
    segments: baseSegmentCount,
    radius: baseObstacleRadius,
  );
}

class _NoAds implements AdService {
  const _NoAds();

  @override
  bool get isRewardedReady => false;

  @override
  Future<bool> showRewarded() async => false;
}
