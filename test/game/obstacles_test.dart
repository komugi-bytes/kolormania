import 'dart:math';

import 'package:colorfun/game/components/obstacles/circle_ring.dart';
import 'package:colorfun/game/components/obstacles/cross_bar.dart';
import 'package:colorfun/game/components/obstacles/double_ring.dart';
import 'package:colorfun/game/components/obstacles/obstacle.dart';
import 'package:colorfun/game/components/obstacles/oscillating_ring.dart';
import 'package:colorfun/game/components/obstacles/pendulum_ring.dart';
import 'package:colorfun/game/components/obstacles/square_ring.dart';
import 'package:colorfun/game/world/obstacle_factory.dart';
import 'package:colorfun/logic/constants.dart';
import 'package:colorfun/logic/difficulty.dart';
import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';

/// The obstacle families, tested where it matters: does the hit test agree with
/// the geometry, and is every spawn the director can produce actually passable?
///
/// The passability sweeps are the important half. The player has no horizontal
/// control, so every obstacle is crossed by the *same* straight line up the
/// centre of the column — which means an obstacle that never opens on that line
/// is not "hard", it is a guaranteed death the player cannot see coming.
void main() {
  const factory = GameObstacleFactory();
  final centre = Vector2(gameWidth / 2, 0);

  SpawnConfig configFor(
    ObstacleKind kind, {
    double radius = baseObstacleRadius,
    int segments = 4,
    double rotationSpeed = 0.8,
    double? amplitude,
  }) {
    return SpawnConfig(
      kind: kind,
      gapAbovePrevious: baseGap,
      rotationSpeed: rotationSpeed,
      segments: kind == ObstacleKind.squareRing ? 4 : segments,
      radius: radius,
      secondaryRotationSpeed:
          kind == ObstacleKind.doubleRing ? -rotationSpeed * 0.75 : null,
      amplitude: amplitude ?? _defaultAmplitude(kind),
    );
  }

  ObstacleComponent build(
    ObstacleKind kind, {
    double radius = baseObstacleRadius,
    int segments = 4,
    double rotationSpeed = 0.8,
    double? amplitude,
    int seed = 20240719,
  }) {
    return factory.create(
      configFor(
        kind,
        radius: radius,
        segments: segments,
        rotationSpeed: rotationSpeed,
        amplitude: amplitude,
      ),
      centre.clone(),
      Random(seed),
    );
  }

  group('factory', () {
    test('maps every kind onto its own component', () {
      expect(build(ObstacleKind.circleRing), isA<CircleRing>());
      expect(build(ObstacleKind.crossBar), isA<CrossBar>());
      expect(build(ObstacleKind.doubleRing), isA<DoubleRing>());
      expect(build(ObstacleKind.squareRing), isA<SquareRing>());
      expect(build(ObstacleKind.pendulum), isA<PendulumRing>());
      expect(build(ObstacleKind.oscillator), isA<OscillatingRing>());
    });

    test('every component reports the kind it was built from', () {
      for (final kind in ObstacleKind.values) {
        expect(build(kind).kind, kind, reason: '$kind');
      }
    });

    test('spawns at the position it is given and starts uncleared', () {
      for (final kind in ObstacleKind.values) {
        final obstacle = build(kind);
        expect(obstacle.position, centre, reason: '$kind');
        expect(obstacle.cleared, isFalse, reason: '$kind');
      }
    });
  });

  group('section colours', () {
    test('every gameplay colour appears, at every segment count', () {
      // The fairness floor: a spawn that omits a colour can be impossible for a
      // player wearing it, whatever the rotation does.
      for (final kind in ObstacleKind.values) {
        for (var segments = 4; segments <= 6; segments++) {
          for (var seed = 0; seed < 12; seed++) {
            final obstacle = build(kind, segments: segments, seed: seed);
            expect(
              obstacle.segmentColors.toSet(),
              {for (var c = 0; c < colorCount; c++) c},
              reason: '$kind, $segments segments, seed $seed',
            );
          }
        }
      }
    });

    test('a double ring colours its two rings independently', () {
      final ring = build(ObstacleKind.doubleRing, seed: 5) as DoubleRing;
      expect(ring.innerSegmentColors.toSet(), {0, 1, 2, 3});
      expect(ring.innerSegmentColors.length, ring.segmentColors.length);
    });

    test('the square frame is always four-edged', () {
      final square =
          factory.create(
                configFor(ObstacleKind.squareRing),
                centre.clone(),
                Random(1),
              )
              as SquareRing;
      expect(square.segmentColors.length, 4);
    });
  });

  group('passability up the centre column', () {
    test('every kind opens for every colour, at default settings', () {
      for (final kind in ObstacleKind.values) {
        final passable = _solvePassability(build(kind, seed: 3));
        for (var color = 0; color < colorCount; color++) {
          expect(
            passable[color],
            isTrue,
            reason: '$kind is never passable for colour $color',
          );
        }
      }
    });

    test('holds at the director\'s hardest settings', () {
      // Smallest radius, fastest rotation, most segments — the corner of the
      // tuning space where a corridor is most likely to have closed up.
      for (final kind in ObstacleKind.values) {
        for (var seed = 0; seed < 4; seed++) {
          final passable = _solvePassability(
            build(
              kind,
              radius: ScoreDifficultyDirector.minRadius,
              segments: 6,
              rotationSpeed: ScoreDifficultyDirector.maxRotationSpeed,
              seed: seed,
            ),
          );
          for (var color = 0; color < colorCount; color++) {
            expect(
              passable[color],
              isTrue,
              reason: '$kind, colour $color, seed $seed, hardest settings',
            );
          }
        }
      }
    });

    test('the solver does reject a genuinely sealed obstacle', () {
      // A ring painted entirely in one colour has no opening for anyone else,
      // and no amount of waiting helps. If this passed, the tests above would
      // be proving nothing.
      final sealed = CircleRing(
        config: configFor(ObstacleKind.circleRing),
        position: centre.clone(),
        rng: Random(1),
      );
      sealed.segmentColors
        ..clear()
        ..addAll([0, 0, 0, 0]);
      final passable = _solvePassability(sealed);
      expect(passable[0], isTrue);
      expect(passable[1], isFalse);
      expect(passable[2], isFalse);
      expect(passable[3], isFalse);
    });
  });

  group('cross bar hub', () {
    test('the pocket is wider than the player at every radius', () {
      for (final radius in [
        ScoreDifficultyDirector.minRadius,
        64.0,
        ScoreDifficultyDirector.maxRadius,
      ]) {
        final cross = build(ObstacleKind.crossBar, radius: radius) as CrossBar;
        // Dead centre, wearing a colour no arm carries: only the hollow hub can
        // save the player here.
        final absent = _colorAbsentFrom(cross.segmentColors);
        expect(
          cross.kills(centre.clone(), playerRadius, absent ?? 0),
          isFalse,
          reason: 'hub is solid at radius $radius',
        );
      }
    });

    test('a mismatched arm still kills out on the arm', () {
      final cross = build(ObstacleKind.crossBar) as CrossBar;
      final armColor = cross.segmentColors[0];
      final other = (armColor + 1) % colorCount;
      // Arm 0 lies along +x at rotation 0, at the far end of the arm.
      final onArm = Vector2(gameWidth / 2 + cross.config.radius, 0);
      expect(cross.kills(onArm, playerRadius, other), isTrue);
      expect(cross.kills(onArm, playerRadius, armColor), isFalse);
    });
  });

  group('double ring', () {
    test('both pockets stay open at every radius the director can ask for', () {
      for (final radius in [
        ScoreDifficultyDirector.minRadius,
        62.0,
        ScoreDifficultyDirector.maxRadius,
      ]) {
        final ring =
            build(ObstacleKind.doubleRing, radius: radius) as DoubleRing;

        // The corridor between the two inflated bands, which is where the
        // player waits for the inner ring to come round.
        final corridor =
            (ring.outerRadius - obstacleStrokeWidth / 2 - playerRadius) -
            (ring.innerRadius + DoubleRing.innerStrokeWidth / 2 + playerRadius);
        expect(
          corridor,
          greaterThanOrEqualTo(DoubleRing.minPocket - 1e-9),
          reason: 'corridor closed at radius $radius',
        );

        // The hollow centre, where they wait to leave.
        final hollow =
            ring.innerRadius - DoubleRing.innerStrokeWidth / 2 - playerRadius;
        expect(
          hollow,
          greaterThanOrEqualTo(DoubleRing.minPocket - 1e-9),
          reason: 'hollow centre closed at radius $radius',
        );
      }
    });

    test('honours the nominal 0.6 factor where the geometry allows', () {
      // A generous radius leaves room for the design's stated ratio.
      final ring =
          factory.create(
                configFor(ObstacleKind.doubleRing, radius: 200),
                centre.clone(),
                Random(1),
              )
              as DoubleRing;
      expect(ring.outerRadius, 200);
      expect(
        ring.innerRadius,
        closeTo(200 * DoubleRing.innerRadiusFactor, 1e-9),
      );
    });

    test('cannot shrink below the radius its two corridors need', () {
      final ring =
          build(
                ObstacleKind.doubleRing,
                radius: ScoreDifficultyDirector.minRadius,
              )
              as DoubleRing;
      expect(ring.outerRadius, DoubleRing.minOuterRadius);
      expect(ring.halfHeight, greaterThan(ScoreDifficultyDirector.minRadius));
    });

    test('the inner ring turns against the outer one', () {
      final ring = build(ObstacleKind.doubleRing) as DoubleRing;
      ring.update(0.5);
      expect(ring.rotation * ring.innerRotation, lessThan(0));
    });
  });

  group('moving families', () {
    test('a pendulum swings clear of the column at full swing', () {
      for (final amplitude in [0.5, 0.75, 1.0]) {
        final pendulum =
            build(ObstacleKind.pendulum, amplitude: amplitude) as PendulumRing;
        var clearedOnce = false;
        for (var t = 0.0; t < 20; t += 1 / 60) {
          pendulum.update(1 / 60);
          if (pendulum.offsetX.abs() >
              pendulum.config.radius + obstacleStrokeWidth / 2 + playerRadius) {
            clearedOnce = true;
            break;
          }
        }
        expect(clearedOnce, isTrue, reason: 'amplitude $amplitude never opens');
      }
    });

    test('a pendulum never travels below its spawn point', () {
      final pendulum = build(ObstacleKind.pendulum) as PendulumRing;
      for (var t = 0.0; t < 20; t += 1 / 60) {
        pendulum.update(1 / 60);
        expect(pendulum.offsetY, lessThanOrEqualTo(1e-9));
      }
    });

    test('an oscillator stays inside its declared amplitude', () {
      final ring =
          build(ObstacleKind.oscillator, amplitude: 26) as OscillatingRing;
      expect(ring.amplitude, 26);
      for (var t = 0.0; t < 20; t += 1 / 60) {
        ring.update(1 / 60);
        // Amplitude is peak travel from the spawn point, not peak-to-peak: the
        // 240px gap clearance depends on reading it that way (§7).
        expect(ring.offsetY.abs(), lessThanOrEqualTo(26 + 1e-9));
      }
    });

    test('an oscillator is capped even if handed a wider amplitude', () {
      final ring =
          build(ObstacleKind.oscillator, amplitude: 500) as OscillatingRing;
      expect(ring.amplitude, lessThanOrEqualTo(30));
    });

    test('halfHeight covers everywhere the movers actually go', () {
      for (final kind in [ObstacleKind.pendulum, ObstacleKind.oscillator]) {
        final obstacle = build(kind);
        final extent = obstacle.halfHeight;
        for (var t = 0.0; t < 30; t += 1 / 60) {
          obstacle.update(1 / 60);
          expect(
            obstacle.offsetY.abs() +
                obstacle.config.radius +
                obstacleStrokeWidth / 2,
            lessThanOrEqualTo(extent + 1e-9),
            reason: '$kind escaped its reported extent',
          );
        }
      }
    });

    test('a pendulum stays inside the play column', () {
      for (final amplitude in [0.5, 0.75, 1.0]) {
        for (final radius in [
          ScoreDifficultyDirector.minRadius,
          ScoreDifficultyDirector.maxRadius,
        ]) {
          final pendulum =
              build(ObstacleKind.pendulum, amplitude: amplitude, radius: radius)
                  as PendulumRing;
          for (var t = 0.0; t < 20; t += 1 / 60) {
            pendulum.update(1 / 60);
            final edge =
                gameWidth / 2 +
                pendulum.offsetX.abs() +
                radius +
                obstacleStrokeWidth / 2;
            expect(
              edge,
              lessThanOrEqualTo(gameWidth),
              reason: 'swung off screen at r=$radius, a=$amplitude',
            );
          }
        }
      }
    });
  });

  group('rotation', () {
    test('the spinning families turn at the configured speed', () {
      const speed = 0.8;
      final circle = build(ObstacleKind.circleRing) as CircleRing;
      final cross = build(ObstacleKind.crossBar) as CrossBar;
      final square = build(ObstacleKind.squareRing) as SquareRing;
      for (final obstacle in [circle, cross, square]) {
        obstacle.update(0.5);
      }
      expect(circle.rotation, closeTo(speed * 0.5, 1e-9));
      expect(cross.rotation, closeTo(speed * 0.5, 1e-9));
      expect(square.rotation, closeTo(speed * 0.5, 1e-9));
    });

    test('a negative speed reverses the spin', () {
      final ring =
          build(ObstacleKind.circleRing, rotationSpeed: -0.8) as CircleRing;
      ring.update(0.5);
      expect(ring.rotation, lessThan(0));
    });
  });
}

/// Decides, for each gameplay colour, whether a player could get from below
/// [obstacle] to above it — the "no configuration may be impossible" rule of §6,
/// checked rather than assumed.
///
/// A straight sweep at a constant climb rate is the wrong model and answers
/// "no" for a plain four-colour ring: the top of the ring holds a different
/// section from the bottom, so nobody can match both on one pass. That is not a
/// broken obstacle, it is the genre — the player crosses the bottom band, waits
/// in the hollow centre while the ring turns, then leaves through the top.
///
/// So this solves the real problem: a forward reachability sweep over
/// `(time, height)` where the player may climb at up to [_maxClimbRate] or hold
/// station, and may never descend. The obstacle is passable for a colour iff
/// some path reaches the far side alive. Returns one verdict per colour index.
List<bool> _solvePassability(
  ObstacleComponent obstacle, {
  double dt = 1 / 60,
  int steps = 1400,
  double cell = 1.5,
}) {
  /// The design's perfect-tapping climb rate (§8). Conservative rounding below
  /// makes the simulated player slightly slower than the real one, so a pass
  /// here is never optimistic.
  const maxClimbRate = 195.0;

  final margin = obstacle.halfHeight + 40;
  final count = (2 * margin / cell).ceil() + 1;
  // Index 0 is the top of the sweep (the exit); the last index is the start,
  // well below the obstacle.
  double yAt(int i) => -margin + i * cell;

  final climbCells = (maxClimbRate * dt / cell).floor();
  final probe = Vector2(gameWidth / 2, 0);

  var reachable = List<List<bool>>.generate(
    colorCount,
    (_) => List<bool>.filled(count, false),
  );
  final passed = List<bool>.filled(colorCount, false);
  for (var c = 0; c < colorCount; c++) {
    reachable[c][count - 1] = true;
  }

  final dead = List<List<bool>>.generate(
    colorCount,
    (_) => List<bool>.filled(count, false),
  );

  for (var step = 0; step < steps; step++) {
    obstacle.update(dt);

    for (var i = 0; i < count; i++) {
      probe.y = yAt(i);
      for (var c = 0; c < colorCount; c++) {
        dead[c][i] = obstacle.kills(probe, playerRadius, c);
      }
    }

    final next = List<List<bool>>.generate(
      colorCount,
      (_) => List<bool>.filled(count, false),
    );
    for (var c = 0; c < colorCount; c++) {
      if (passed[c]) continue;
      for (var i = 0; i < count; i++) {
        if (dead[c][i]) continue;
        // Reachable from where the player could have been last frame: the same
        // cell (holding station) or up to [climbCells] below it.
        final from = i;
        final to = (i + climbCells).clamp(0, count - 1);
        for (var j = from; j <= to; j++) {
          if (reachable[c][j]) {
            next[c][i] = true;
            break;
          }
        }
      }
      if (next[c][0]) {
        passed[c] = true;
      }
    }
    reachable = next;

    if (passed.every((p) => p)) break;
  }

  return passed;
}

double? _defaultAmplitude(ObstacleKind kind) => switch (kind) {
  ObstacleKind.pendulum => 0.75,
  ObstacleKind.oscillator => 24,
  _ => null,
};

/// A colour none of [segmentColors] carries, or null if they carry them all.
int? _colorAbsentFrom(List<int> segmentColors) {
  for (var c = 0; c < colorCount; c++) {
    if (!segmentColors.contains(c)) return c;
  }
  return null;
}
