import 'dart:math';

import 'package:colorfun/logic/constants.dart';
import 'package:colorfun/logic/difficulty.dart';
import 'package:colorfun/logic/spawn_planner.dart';
import 'package:flutter_test/flutter_test.dart';

const planner = SpawnPlanner();

SpawnConfig configWithGap(double gap) => SpawnConfig(
  kind: ObstacleKind.circleRing,
  gapAbovePrevious: gap,
  rotationSpeed: 0.45,
  segments: 4,
  radius: 70,
);

void main() {
  group('SpawnPlanner.plan', () {
    test('the obstacle sits exactly one gap above the previous one', () {
      final plan = planner.plan(
        config: configWithGap(300),
        previousObstacleY: 0,
      );
      expect(plan.obstacleY, -300);
    });

    test('the world climbs in -y, so every element is above the previous', () {
      final plan = planner.plan(
        config: configWithGap(300),
        previousObstacleY: 1000,
      );
      expect(plan.obstacleY, lessThan(plan.switcherY));
      expect(plan.switcherY, lessThan(plan.starY));
      expect(plan.starY, lessThan(1000));
    });

    test('the switcher keeps its 110px lead at the widest gap', () {
      final plan = planner.plan(
        config: configWithGap(300),
        previousObstacleY: 0,
      );
      expect(plan.switcherLead, greaterThanOrEqualTo(switcherLeadDistance));
      expect(plan.switcherLead, 150);
    });

    test('the switcher keeps its 110px lead at the tightest gap', () {
      final plan = planner.plan(
        config: configWithGap(240),
        previousObstacleY: 0,
      );
      expect(plan.switcherLead, greaterThanOrEqualTo(switcherLeadDistance));
      expect(plan.switcherLead, 120);
    });

    test('fairness wins over clearance if a gap is ever tightened too far', () {
      // Not a gap the director produces, but the rule must not be silently
      // droppable if someone retunes the curve.
      final plan = planner.plan(
        config: configWithGap(120),
        previousObstacleY: 0,
      );
      expect(plan.switcherLead, switcherLeadDistance);
    });

    test('the star never sits in the switcher reaction window', () {
      for (final gap in [240.0, 260.0, 280.0, 300.0]) {
        final plan = planner.plan(
          config: configWithGap(gap),
          previousObstacleY: 0,
        );
        expect(
          plan.starY,
          greaterThanOrEqualTo(plan.switcherY),
          reason: 'gap $gap: the star must be below the switcher',
        );
      }
    });

    test('positions are relative, not absolute', () {
      final low = planner.plan(
        config: configWithGap(280),
        previousObstacleY: 0,
      );
      final high = planner.plan(
        config: configWithGap(280),
        previousObstacleY: -12000,
      );
      expect(high.obstacleY - low.obstacleY, -12000);
      expect(high.switcherY - low.switcherY, -12000);
      expect(high.starY - low.starY, -12000);
    });

    test('planning is pure - same input, same plan', () {
      final config = configWithGap(300);
      final a = planner.plan(config: config, previousObstacleY: -400);
      final b = planner.plan(config: config, previousObstacleY: -400);
      expect(a.toString(), b.toString());
      expect(a.obstacleY, b.obstacleY);
      expect(a.switcherY, b.switcherY);
      expect(a.starY, b.starY);
    });

    test('the plan carries its config through unchanged', () {
      final config = configWithGap(300);
      final plan = planner.plan(config: config, previousObstacleY: 0);
      expect(identical(plan.config, config), isTrue);
    });

    test('every director-produced gap respects the fairness rule', () {
      const director = ScoreDifficultyDirector();
      final rng = Random(2026);
      var y = 0.0;
      for (var score = 0; score < 300; score++) {
        final plan = planner.plan(
          config: director.next(score, rng),
          previousObstacleY: y,
        );
        expect(
          plan.switcherLead,
          greaterThanOrEqualTo(switcherLeadDistance),
          reason: 'score $score',
        );
        y = plan.obstacleY;
      }
    });
  });
}
