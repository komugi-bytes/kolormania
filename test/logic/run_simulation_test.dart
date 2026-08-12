import 'dart:math';

import 'package:colorfun/logic/constants.dart';
import 'package:colorfun/logic/difficulty.dart';
import 'package:colorfun/logic/spawn_planner.dart';
import 'package:flutter_test/flutter_test.dart';

/// The design's headline definition-of-done: a seeded 100-obstacle run must
/// never produce an impossible configuration (design 12).
///
/// "Impossible" is checked against the tuning baseline rather than against the
/// director's own tables, so retuning the curve into something unplayable fails
/// here rather than in playtest.

/// Apex of a single jump: `v^2 / 2g`. ~117px.
const double apexHeight = jumpImpulse * jumpImpulse / (2 * gravity);

/// Sustained climb rate with perfect tapping: apex over time-to-apex. ~195px/s.
const double maxClimbRate = apexHeight / (-jumpImpulse / gravity);

/// A gap the player cannot cross inside this many seconds of flawless play
/// reads as a dead run rather than a challenge.
const double maxTraversalSeconds = 2.0;

/// Vertical half-extent of a spawned obstacle, including the sweep of anything
/// that moves vertically.
double halfExtentOf(SpawnConfig c) {
  final base = c.radius + obstacleStrokeWidth / 2;
  return c.kind == ObstacleKind.oscillator ? base + (c.amplitude ?? 0) : base;
}

void main() {
  test('tuning baseline still matches the documented derivations', () {
    expect(apexHeight, closeTo(117, 1));
    expect(maxClimbRate, closeTo(195, 1));
  });

  group('seeded 100-obstacle run', () {
    const director = ScoreDifficultyDirector();
    const planner = SpawnPlanner();

    for (final seed in [1, 7, 1234, 99999]) {
      test('seed $seed produces no impossible configuration', () {
        final rng = Random(seed);
        var previousY = 0.0;
        SpawnConfig? previous;

        for (var score = 0; score < 100; score++) {
          final config = director.next(score, rng);
          final plan = planner.plan(
            config: config,
            previousObstacleY: previousY,
          );
          final where = 'seed $seed, score $score, $config';

          // --- Levers stay inside their design 7 envelopes. ---
          expect(
            config.rotationSpeed.abs(),
            lessThanOrEqualTo(ScoreDifficultyDirector.maxRotationSpeed + 1e-9),
            reason: where,
          );
          expect(config.rotationSpeed, isNot(0), reason: where);
          expect(config.segments, greaterThanOrEqualTo(3), reason: where);
          expect(config.segments, lessThanOrEqualTo(6), reason: where);
          expect(
            config.radius,
            greaterThanOrEqualTo(ScoreDifficultyDirector.minRadius),
            reason: where,
          );
          expect(config.radius, lessThanOrEqualTo(70), reason: where);
          expect(
            obstacleUnlockScore[config.kind],
            lessThanOrEqualTo(score),
            reason: where,
          );

          // --- The gap is climbable. ---
          expect(
            config.gapAbovePrevious / maxClimbRate,
            lessThanOrEqualTo(maxTraversalSeconds),
            reason: '$where: gap needs too many perfect jumps',
          );
          expect(
            config.gapAbovePrevious,
            greaterThanOrEqualTo(ScoreDifficultyDirector.minGap),
            reason: where,
          );

          // --- Consecutive obstacles leave the player room to exist. ---
          if (previous != null) {
            final clearance =
                config.gapAbovePrevious -
                halfExtentOf(previous) -
                halfExtentOf(config);
            expect(
              clearance,
              greaterThanOrEqualTo(2 * playerRadius),
              reason: '$where: only ${clearance}px of free column',
            );
          }

          // --- Fairness: the switcher leads the obstacle it guards. ---
          expect(
            plan.switcherLead,
            greaterThanOrEqualTo(switcherLeadDistance - 1e-9),
            reason: where,
          );
          // ...and both pickups live strictly inside the gap.
          expect(plan.switcherY, greaterThan(plan.obstacleY), reason: where);
          expect(plan.switcherY, lessThan(previousY), reason: where);
          expect(
            plan.starY,
            greaterThanOrEqualTo(plan.switcherY),
            reason: where,
          );
          expect(plan.starY, lessThan(previousY), reason: where);

          previous = config;
          previousY = plan.obstacleY;
        }

        // A 100-obstacle run must actually be a climb, not a shuffle.
        expect(previousY, lessThan(-100 * ScoreDifficultyDirector.minGap + 1));
      });
    }

    test('a 100-obstacle run shows off the whole catalogue', () {
      final rng = Random(3);
      final seen = <ObstacleKind>{};
      for (var score = 0; score < 100; score++) {
        seen.add(director.next(score, rng).kind);
      }
      expect(seen, ObstacleKind.values.toSet());
    });

    test('two identically seeded runs are byte-identical', () {
      List<String> run(int seed) {
        final rng = Random(seed);
        const planner = SpawnPlanner();
        var y = 0.0;
        final out = <String>[];
        for (var score = 0; score < 100; score++) {
          final plan = planner.plan(
            config: director.next(score, rng),
            previousObstacleY: y,
          );
          out.add(plan.toString());
          y = plan.obstacleY;
        }
        return out;
      }

      expect(run(555), run(555));
      expect(run(555), isNot(run(556)));
    });
  });
}
