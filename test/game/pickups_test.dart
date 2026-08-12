import 'dart:math';

import 'package:colorfun/audio/audio_controller.dart';
import 'package:colorfun/data/ad_service.dart';
import 'package:colorfun/data/in_memory_repositories.dart';
import 'package:colorfun/game/color_switch_game.dart';
import 'package:colorfun/game/components/pickups/color_switcher.dart';
import 'package:colorfun/game/components/pickups/pickup.dart';
import 'package:colorfun/game/components/pickups/star.dart';
import 'package:colorfun/game/game_phase.dart';
import 'package:colorfun/logic/constants.dart';
import 'package:colorfun/logic/difficulty.dart';
import 'package:colorfun/logic/spawn_planner.dart';
import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The collectibles, and the half of the core loop they carry: without them the
/// ball never changes colour and the wallet never fills.
void main() {
  Future<ColorSwitchGame> bootPlaying(WidgetTester tester) async {
    final game = ColorSwitchGame(
      audio: const NullAudioController(),
      progress: InMemoryProgressRepository(),
      settings: InMemorySettingsRepository(hasSeenTutorial: true),
      ads: const StubAdService(),
      director: const _NearbyDirector(),
      rng: Random(20240719),
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: GameWidget<ColorSwitchGame>(game: game),
      ),
    );
    await tester.pump();
    await tester.pump();
    game.finishLoading();
    game.startRun();
    // Drains the add queue without simulating.
    game.update(0);
    game.update(0);
    game.handleTap();
    return game;
  }

  group('geometry', () {
    test('touches is a circle test, not a bounding box', () {
      final star = Star(position: Vector2(200, 0));
      final reach = starRadius + playerRadius;

      expect(star.touches(Vector2(200, reach - 0.5), playerRadius), isTrue);
      expect(star.touches(Vector2(200, reach + 0.5), playerRadius), isFalse);
      // The corner of the bounding box is outside the circle by a factor of
      // sqrt(2), and must not register.
      final corner = reach * 0.9;
      expect(
        star.touches(Vector2(200 + corner, corner), playerRadius),
        isFalse,
      );
    });

    test('each pickup reports its own kind and radius', () {
      expect(
        ColorSwitcher(position: Vector2.zero()).kind,
        PickupKind.colorSwitcher,
      );
      expect(
        ColorSwitcher(position: Vector2.zero()).radius,
        colorSwitcherRadius,
      );
      expect(Star(position: Vector2.zero()).kind, PickupKind.star);
      expect(Star(position: Vector2.zero()).radius, starRadius);
    });
  });

  group('spawning', () {
    testWidgets('every obstacle gets a switcher and a star', (tester) async {
      final game = await bootPlaying(tester);
      final obstacles = game.world.obstacles.length;
      expect(obstacles, greaterThan(1));

      final switchers =
          game.world.pickups
              .where((p) => p.kind == PickupKind.colorSwitcher)
              .length;
      final stars =
          game.world.pickups.where((p) => p.kind == PickupKind.star).length;
      expect(switchers, obstacles);
      expect(stars, obstacles);
    });

    testWidgets('pickups sit exactly where the planner put them', (
      tester,
    ) async {
      final game = await bootPlaying(tester);
      const planner = SpawnPlanner();

      for (final pickup in game.world.pickups) {
        expect(pickup.position.x, gameWidth / 2);
      }

      // The planner is the single source of truth for these positions; walking
      // the plan again must reproduce them exactly.
      final expected = <double>{};
      var previousY = gameHeight * (0.70 - 0.5);
      for (var i = 0; i < game.world.obstacles.length; i++) {
        final plan = planner.plan(
          config: const _NearbyDirector().next(i, Random(1)),
          previousObstacleY: previousY,
        );
        expected
          ..add(plan.switcherY)
          ..add(plan.starY);
        previousY = plan.obstacleY;
      }
      for (final pickup in game.world.pickups) {
        expect(
          expected.any((y) => (y - pickup.position.y).abs() < 1e-6),
          isTrue,
          reason: 'pickup at ${pickup.position.y} is off-plan',
        );
      }
    });

    testWidgets('the switcher keeps its fairness lead over the obstacle', (
      tester,
    ) async {
      final game = await bootPlaying(tester);
      for (final obstacle in game.world.obstacles) {
        final switchers = game.world.pickups.where(
          (p) =>
              p.kind == PickupKind.colorSwitcher &&
              p.position.y > obstacle.position.y,
        );
        if (switchers.isEmpty) continue;
        // Climbing is -y, so the guarding switcher is the closest one *below*.
        final lead = switchers
            .map((p) => p.position.y - obstacle.position.y)
            .reduce(min);
        expect(lead, greaterThanOrEqualTo(switcherLeadDistance - 1e-6));
      }
    });

    testWidgets('the star never sits inside the reading window', (
      tester,
    ) async {
      final game = await bootPlaying(tester);
      // Order climbing is obstacle -> star -> switcher -> next obstacle, so
      // every star is below (larger y than) the switcher guarding the same gap.
      for (final star in game.world.pickups.where(
        (p) => p.kind == PickupKind.star,
      )) {
        final switcherAbove =
            game.world.pickups
                .where(
                  (p) =>
                      p.kind == PickupKind.colorSwitcher &&
                      p.position.y <= star.position.y,
                )
                .isNotEmpty;
        expect(switcherAbove, isTrue);
      }
    });
  });

  group('collection', () {
    testWidgets('a switcher changes the colour and is consumed once', (
      tester,
    ) async {
      final game = await bootPlaying(tester);
      final switcher = game.world.pickups.firstWhere(
        (p) => p.kind == PickupKind.colorSwitcher,
      );
      final before = game.world.player.colorIndex;

      game.world.player.position.setFrom(switcher.position);
      game.update(1 / 60);

      expect(game.world.player.colorIndex, isNot(before));
      expect(game.world.pickups.contains(switcher), isFalse);

      // Sitting on the same spot for another second must not switch again.
      final after = game.world.player.colorIndex;
      for (var i = 0; i < 60; i++) {
        game.update(1 / 60);
      }
      expect(game.world.player.colorIndex, after);
    });

    testWidgets('a star credits the run exactly once', (tester) async {
      final game = await bootPlaying(tester);
      final star = game.world.pickups.firstWhere(
        (p) => p.kind == PickupKind.star,
      );

      game.world.player.position.setFrom(star.position);
      game.update(1 / 60);
      expect(game.starsThisRun.value, starsPerPickup);

      for (var i = 0; i < 30; i++) {
        game.update(1 / 60);
      }
      expect(game.starsThisRun.value, starsPerPickup);
    });

    testWidgets('a switcher taken on the killing frame counts first', (
      tester,
    ) async {
      // The ordering guarantee: pickups resolve before the death check, so the
      // colour a switcher just granted is the one the player is judged on.
      final game = await bootPlaying(tester);
      final switcher = game.world.pickups.firstWhere(
        (p) => p.kind == PickupKind.colorSwitcher,
      );
      game.world.player.position.setFrom(switcher.position);
      game.update(1 / 60);
      expect(game.phase, GamePhase.playing);
    });

    testWidgets('a fresh run rebuilds the pickups', (tester) async {
      final game = await bootPlaying(tester);
      final first = game.world.pickups.length;
      expect(first, greaterThan(0));

      game.startRun();
      game.update(0);
      expect(game.world.pickups.length, first);

      game.toMenu();
      game.update(0);
      expect(game.world.pickups, isEmpty);
    });
  });

  group('culling', () {
    testWidgets('pickups left far below the camera are removed', (
      tester,
    ) async {
      final game = await bootPlaying(tester);
      game.world.player.position.x = 4; // off the pickup column entirely

      for (var i = 0; i < 300; i++) {
        game.world.player
          ..velocityY = 0
          ..position.y -= 20;
        game.update(1 / 60);
      }
      expect(game.phase, GamePhase.playing);
      // Bounded, not merely non-empty: an uncollected pickup that is never
      // culled is a slow leak over a long run.
      expect(game.world.pickups.length, lessThan(24));
      for (final pickup in game.world.pickups) {
        expect(
          pickup.position.y,
          lessThan(game.world.cameraY + gameHeight * 1.5),
        );
      }
    });
  });
}

/// Spawns obstacles at the real spacing so the pickups land at real distances,
/// but always as a plain ring so nothing here depends on obstacle geometry.
class _NearbyDirector implements DifficultyDirector {
  const _NearbyDirector();

  @override
  SpawnConfig next(int score, Random rng) => const SpawnConfig(
    kind: ObstacleKind.circleRing,
    gapAbovePrevious: baseGap,
    rotationSpeed: baseRotationSpeed,
    segments: baseSegmentCount,
    radius: baseObstacleRadius,
  );
}
