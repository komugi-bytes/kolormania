import 'dart:math';

import 'package:colorfun/logic/difficulty.dart';
import 'package:flutter_test/flutter_test.dart';

const director = ScoreDifficultyDirector();

/// Kind-independent levers, sampled with a fixed rng so only [score] varies.
double speedAt(int score) =>
    director.next(score, Random(1)).rotationSpeed.abs();
double gapAt(int score) => director.next(score, Random(1)).gapAbovePrevious;
double radiusAt(int score) => director.next(score, Random(1)).radius;

/// The scheduled segment count. Square frames are pinned to four edges, so the
/// schedule is the maximum seen across a spread of draws.
int segmentsAt(int score) {
  var best = 0;
  for (var seed = 0; seed < 40; seed++) {
    final n = director.next(score, Random(seed)).segments;
    if (n > best) best = n;
  }
  return best;
}

final Map<int, Set<ObstacleKind>> _poolCache = {};

/// Every kind the director will actually produce at [score].
Set<ObstacleKind> poolAt(int score) => _poolCache.putIfAbsent(
  score,
  () => {
    for (var seed = 0; seed < 400; seed++)
      director.next(score, Random(seed)).kind,
  },
);

/// Scores at which [lever] changes value, scanning `1..upTo`.
List<int> stepScoresOf(num Function(int) lever, int upTo) => [
  for (var s = 1; s <= upTo; s++)
    if (lever(s) != lever(s - 1)) s,
];

void main() {
  group('Space Fun authored waves', () {
    const spaceDirector = SpaceFunDifficultyDirector();

    test('introduces a ring, double ring, ring launch window', () {
      final configs = [
        for (var score = 14; score <= 16; score++)
          spaceDirector.next(score, Random(7)),
      ];

      expect(configs.map((config) => config.kind), [
        ObstacleKind.circleRing,
        ObstacleKind.doubleRing,
        ObstacleKind.circleRing,
      ]);
      expect(configs.map((config) => config.rotationSpeed.sign), [1, -1, 1]);
      expect(configs[1].secondaryRotationSpeed!.sign, 1);
    });

    test('introduces a pendulum slingshot around a satellite', () {
      final configs = [
        for (var score = 45; score <= 47; score++)
          spaceDirector.next(score, Random(11)),
      ];

      expect(configs.map((config) => config.kind), [
        ObstacleKind.pendulum,
        ObstacleKind.oscillator,
        ObstacleKind.pendulum,
      ]);
      expect(configs.first.amplitude, .78);
      expect(configs[1].amplitude, 26);
    });

    test('orbital formations remain reproducible', () {
      final a = Random(1969);
      final b = Random(1969);
      for (var score = 0; score < 100; score++) {
        expect(
          spaceDirector.next(score, a).toString(),
          spaceDirector.next(score, b).toString(),
        );
      }
    });
  });

  group('Gem Fun authored waves', () {
    const gemDirector = GemFunDifficultyDirector();

    test('introduces a round, square, round facet formation', () {
      final configs = [
        for (var score = 22; score <= 24; score++)
          gemDirector.next(score, Random(7)),
      ];

      expect(configs.map((config) => config.kind), [
        ObstacleKind.circleRing,
        ObstacleKind.squareRing,
        ObstacleKind.circleRing,
      ]);
      expect(configs.map((config) => config.rotationSpeed.sign), [1, -1, 1]);
    });

    test('introduces double-ring refraction around a moving centre', () {
      final configs = [
        for (var score = 42; score <= 44; score++)
          gemDirector.next(score, Random(11)),
      ];

      expect(configs.map((config) => config.kind), [
        ObstacleKind.doubleRing,
        ObstacleKind.oscillator,
        ObstacleKind.doubleRing,
      ]);
      expect(configs.first.secondaryRotationSpeed, isNotNull);
      expect(configs[1].amplitude, 24);
    });

    test('crystal formations remain reproducible', () {
      final a = Random(8080);
      final b = Random(8080);
      for (var score = 0; score < 100; score++) {
        expect(
          gemDirector.next(score, a).toString(),
          gemDirector.next(score, b).toString(),
        );
      }
    });
  });

  group('Animal Fun authored waves', () {
    const animalDirector = AnimalFunDifficultyDirector();

    test('introduces a cross, circle, cross guard formation', () {
      final configs = [
        for (var score = 10; score <= 12; score++)
          animalDirector.next(score, Random(7)),
      ];

      expect(configs.map((config) => config.kind), [
        ObstacleKind.crossBar,
        ObstacleKind.circleRing,
        ObstacleKind.crossBar,
      ]);
      expect(configs.map((config) => config.rotationSpeed.sign), [1, -1, 1]);
    });

    test('introduces a pendulum, oscillator, pendulum pounce', () {
      final configs = [
        for (var score = 44; score <= 46; score++)
          animalDirector.next(score, Random(11)),
      ];

      expect(configs.map((config) => config.kind), [
        ObstacleKind.pendulum,
        ObstacleKind.oscillator,
        ObstacleKind.pendulum,
      ]);
      expect(configs[0].amplitude, .68);
      expect(configs[1].amplitude, 20);
    });

    test('pack formations remain reproducible', () {
      final a = Random(2024);
      final b = Random(2024);
      for (var score = 0; score < 100; score++) {
        expect(
          animalDirector.next(score, a).toString(),
          animalDirector.next(score, b).toString(),
        );
      }
    });
  });

  group('Candy Fun authored waves', () {
    const candyDirector = CandyFunDifficultyDirector();

    test('introduces a circle, double, circle swirl', () {
      final configs = [
        for (var score = 16; score <= 18; score++)
          candyDirector.next(score, Random(7)),
      ];

      expect(configs.map((config) => config.kind), [
        ObstacleKind.circleRing,
        ObstacleKind.doubleRing,
        ObstacleKind.circleRing,
      ]);
      expect(configs.map((config) => config.rotationSpeed.sign), [1, -1, 1]);
      expect(configs[1].secondaryRotationSpeed!.sign, 1);
    });

    test('introduces a square wrapper around a moving center', () {
      final configs = [
        for (var score = 45; score <= 47; score++)
          candyDirector.next(score, Random(11)),
      ];

      expect(configs.map((config) => config.kind), [
        ObstacleKind.squareRing,
        ObstacleKind.oscillator,
        ObstacleKind.squareRing,
      ]);
      expect(configs[1].amplitude, 20);
      expect(configs.first.amplitude, isNull);
    });

    test('confectionery waves remain reproducible', () {
      final a = Random(31415);
      final b = Random(31415);
      for (var score = 0; score < 100; score++) {
        expect(
          candyDirector.next(score, a).toString(),
          candyDirector.next(score, b).toString(),
        );
      }
    });
  });

  group('Shape Fun authored waves', () {
    const shapeDirector = ShapeFunDifficultyDirector();

    test('introduces a circle, square, cross geometry study', () {
      final configs = [
        for (var score = 24; score <= 26; score++)
          shapeDirector.next(score, Random(7)),
      ];

      expect(configs.map((config) => config.kind), [
        ObstacleKind.circleRing,
        ObstacleKind.squareRing,
        ObstacleKind.crossBar,
      ]);
      expect(configs.map((config) => config.rotationSpeed.sign), [1, -1, 1]);
    });

    test('introduces a symmetric moving blueprint', () {
      final configs = [
        for (var score = 44; score <= 46; score++)
          shapeDirector.next(score, Random(11)),
      ];

      expect(configs.map((config) => config.kind), [
        ObstacleKind.oscillator,
        ObstacleKind.doubleRing,
        ObstacleKind.oscillator,
      ]);
      expect(configs[0].amplitude, 22);
      expect(configs[1].secondaryRotationSpeed!.sign, 1);
      expect(configs[2].amplitude, 22);
    });

    test('blueprint waves remain reproducible', () {
      final a = Random(901);
      final b = Random(901);
      for (var score = 0; score < 100; score++) {
        expect(
          shapeDirector.next(score, a).toString(),
          shapeDirector.next(score, b).toString(),
        );
      }
    });
  });

  group('Fruit Fun authored waves', () {
    const fruitDirector = FruitFunDifficultyDirector();

    test('introduces a double-ring fruit wheel sequence', () {
      final configs = [
        for (var score = 16; score <= 18; score++)
          fruitDirector.next(score, Random(7)),
      ];

      expect(configs.map((config) => config.kind), [
        ObstacleKind.doubleRing,
        ObstacleKind.circleRing,
        ObstacleKind.doubleRing,
      ]);
      expect(configs.map((config) => config.rotationSpeed.sign), [1, -1, 1]);
      expect(configs.first.secondaryRotationSpeed!.sign, -1);
    });

    test('introduces a pendulum branch corridor in advanced runs', () {
      final configs = [
        for (var score = 34; score <= 36; score++)
          fruitDirector.next(score, Random(11)),
      ];

      expect(configs.map((config) => config.kind), [
        ObstacleKind.pendulum,
        ObstacleKind.circleRing,
        ObstacleKind.pendulum,
      ]);
      expect(configs.first.amplitude, .72);
      expect(configs[1].amplitude, isNull);
    });

    test('orchard waves remain reproducible', () {
      final a = Random(5150);
      final b = Random(5150);
      for (var score = 0; score < 100; score++) {
        expect(
          fruitDirector.next(score, a).toString(),
          fruitDirector.next(score, b).toString(),
        );
      }
    });
  });

  group('Color Fun authored waves', () {
    const colorDirector = ColorFunDifficultyDirector();

    test('introduces an alternating ring, cross, ring sequence', () {
      final configs = [
        for (var score = 10; score <= 12; score++)
          colorDirector.next(score, Random(7)),
      ];

      expect(configs.map((config) => config.kind), [
        ObstacleKind.circleRing,
        ObstacleKind.crossBar,
        ObstacleKind.circleRing,
      ]);
      expect(configs.map((config) => config.rotationSpeed.sign), [1, -1, 1]);
    });

    test('introduces a mirrored frame corridor in advanced runs', () {
      final configs = [
        for (var score = 28; score <= 30; score++)
          colorDirector.next(score, Random(11)),
      ];

      expect(configs.map((config) => config.kind), [
        ObstacleKind.squareRing,
        ObstacleKind.crossBar,
        ObstacleKind.squareRing,
      ]);
      expect(configs.every((config) => config.segments == 4), isTrue);
      expect(configs.every((config) => config.amplitude == null), isTrue);
    });

    test('authored waves remain reproducible', () {
      final a = Random(4242);
      final b = Random(4242);
      for (var score = 0; score < 100; score++) {
        expect(
          colorDirector.next(score, a).toString(),
          colorDirector.next(score, b).toString(),
        );
      }
    });
  });

  group('lever ranges', () {
    test('rotation speed climbs 0.45 to 1.10 and stops there', () {
      expect(
        speedAt(0),
        closeTo(ScoreDifficultyDirector.minRotationSpeed, 1e-9),
      );
      expect(
        speedAt(49),
        closeTo(ScoreDifficultyDirector.maxRotationSpeed, 1e-9),
      );
      for (var s = 0; s <= 400; s++) {
        expect(speedAt(s), greaterThanOrEqualTo(0.45));
        expect(speedAt(s), lessThanOrEqualTo(1.10 + 1e-9));
      }
    });

    test('rotation speed reaches its cap by score 50, per design 7', () {
      expect(speedAt(50), closeTo(1.10, 1e-9));
    });

    test('rotation speed is monotonically non-decreasing', () {
      for (var s = 1; s <= 200; s++) {
        expect(speedAt(s), greaterThanOrEqualTo(speedAt(s - 1)));
      }
    });

    test('direction is randomised but magnitude is not', () {
      final signs = {
        for (var seed = 0; seed < 40; seed++)
          director.next(10, Random(seed)).rotationSpeed.sign,
      };
      expect(signs, {1.0, -1.0});
      final magnitudes = {
        for (var seed = 0; seed < 40; seed++)
          director.next(10, Random(seed)).rotationSpeed.abs(),
      };
      expect(magnitudes, hasLength(1));
    });

    test('gap tightens from 300 to 240 and never below', () {
      expect(gapAt(0), 300);
      expect(gapAt(30), 300, reason: 'gap only steps *after* score 30');
      for (var s = 0; s <= 400; s++) {
        expect(gapAt(s), inInclusiveRange(240, 300));
      }
      expect(gapAt(200), 240);
    });

    test('radius shrinks from 70 to a hard floor of 58', () {
      expect(radiusAt(0), 70);
      expect(radiusAt(40), 70, reason: 'radius only steps *after* score 40');
      for (var s = 0; s <= 1000; s++) {
        expect(radiusAt(s), inInclusiveRange(58, 70));
      }
      expect(radiusAt(500), 58);
    });

    test('segments go 4 to 6 after score 25 and never below 3', () {
      expect(segmentsAt(0), 4);
      expect(segmentsAt(25), 4, reason: 'segments only step *after* score 25');
      for (var s = 0; s <= 400; s++) {
        expect(segmentsAt(s), inInclusiveRange(4, 6));
      }
      expect(segmentsAt(200), 6);
    });

    test('square frames always have exactly four edges', () {
      for (var s = 20; s <= 200; s++) {
        for (var seed = 0; seed < 20; seed++) {
          final c = director.next(s, Random(seed));
          if (c.kind == ObstacleKind.squareRing) expect(c.segments, 4);
        }
      }
    });
  });

  group('plateaus', () {
    test('each lever holds for 5 to 8 obstacles between steps', () {
      final levers = <String, List<int>>{
        'rotation': stepScoresOf(speedAt, 60),
        'gap': stepScoresOf(gapAt, 60),
        'radius': stepScoresOf(radiusAt, 60),
        'segments': stepScoresOf(segmentsAt, 60),
      };
      for (final entry in levers.entries) {
        final steps = entry.value;
        expect(steps, isNotEmpty, reason: '${entry.key} never steps');
        for (var i = 1; i < steps.length; i++) {
          expect(
            steps[i] - steps[i - 1],
            inInclusiveRange(5, 8),
            reason: '${entry.key} step ${steps[i]} is too close to the last',
          );
        }
        expect(
          steps.first,
          greaterThanOrEqualTo(5),
          reason: '${entry.key} steps before the opening plateau ends',
        );
      }
    });

    test('no two levers ever step on the same spawn', () {
      final all = <int, List<String>>{};
      void record(String name, List<int> steps) {
        for (final s in steps) {
          all.putIfAbsent(s, () => []).add(name);
        }
      }

      record('rotation', stepScoresOf(speedAt, 60));
      record('gap', stepScoresOf(gapAt, 60));
      record('radius', stepScoresOf(radiusAt, 60));
      record('segments', stepScoresOf(segmentsAt, 60));
      // A kind step is either an unlock or the pool widening two spawns later.
      record('kind', [
        for (var s = 1; s <= 60; s++)
          if (poolAt(s).length != poolAt(s - 1).length ||
              !poolAt(s).containsAll(poolAt(s - 1)))
            s,
      ]);

      for (final entry in all.entries) {
        expect(
          entry.value,
          hasLength(1),
          reason: 'score ${entry.key} steps ${entry.value.join(" + ")}',
        );
      }
    });
  });

  group('unlock boundaries', () {
    void expectSolo(int score, ObstacleKind kind) {
      expect(poolAt(score), {kind}, reason: 'score $score should be solo');
    }

    test('circleRing is the only kind before score 6', () {
      for (var s = 0; s <= 5; s++) {
        expect(poolAt(s), {ObstacleKind.circleRing});
      }
    });

    test('score 5 / 6: crossBar unlocks and arrives alone', () {
      expect(poolAt(5), isNot(contains(ObstacleKind.crossBar)));
      expectSolo(6, ObstacleKind.crossBar);
      expectSolo(7, ObstacleKind.crossBar);
      expect(poolAt(8), {ObstacleKind.circleRing, ObstacleKind.crossBar});
    });

    test('score 11 / 12: doubleRing unlocks and arrives alone', () {
      expect(poolAt(11), isNot(contains(ObstacleKind.doubleRing)));
      expectSolo(12, ObstacleKind.doubleRing);
      expectSolo(13, ObstacleKind.doubleRing);
      expect(poolAt(14), contains(ObstacleKind.doubleRing));
      expect(poolAt(14), hasLength(3));
    });

    test('score 19 / 20: squareRing unlocks and arrives alone', () {
      expect(poolAt(19), isNot(contains(ObstacleKind.squareRing)));
      expectSolo(20, ObstacleKind.squareRing);
      expectSolo(21, ObstacleKind.squareRing);
      expect(poolAt(22), hasLength(4));
    });

    test('score 29 / 30: pendulum unlocks and arrives alone', () {
      expect(poolAt(29), isNot(contains(ObstacleKind.pendulum)));
      expectSolo(30, ObstacleKind.pendulum);
      expectSolo(31, ObstacleKind.pendulum);
      expect(poolAt(32), hasLength(5));
    });

    test('score 39 / 40: oscillator unlocks and arrives alone', () {
      expect(poolAt(39), isNot(contains(ObstacleKind.oscillator)));
      expectSolo(40, ObstacleKind.oscillator);
      expectSolo(41, ObstacleKind.oscillator);
      expect(poolAt(42), hasLength(6));
      expect(poolAt(42), ObstacleKind.values.toSet());
    });

    test('a locked kind never appears', () {
      for (var s = 0; s <= 60; s++) {
        for (final kind in poolAt(s)) {
          expect(obstacleUnlockScore[kind], lessThanOrEqualTo(s));
        }
      }
    });

    test('the solo window is exactly the documented length', () {
      expect(ScoreDifficultyDirector.soloIntroSpawns, greaterThanOrEqualTo(2));
      for (final entry in obstacleUnlockScore.entries) {
        if (entry.value == 0) continue;
        for (var i = 0; i < ScoreDifficultyDirector.soloIntroSpawns; i++) {
          expect(poolAt(entry.value + i), {entry.key});
        }
      }
    });
  });

  group('kind-specific extras', () {
    test('secondaryRotationSpeed exists only for doubleRing', () {
      for (var s = 0; s <= 60; s++) {
        for (var seed = 0; seed < 10; seed++) {
          final c = director.next(s, Random(seed));
          expect(
            c.secondaryRotationSpeed != null,
            c.kind == ObstacleKind.doubleRing,
            reason: '$c',
          );
        }
      }
    });

    test('the inner ring of a doubleRing counter-rotates', () {
      final c = director.next(12, Random(3));
      expect(c.kind, ObstacleKind.doubleRing);
      expect(c.secondaryRotationSpeed!.sign, -c.rotationSpeed.sign);
      expect(
        c.secondaryRotationSpeed!.abs(),
        lessThan(ScoreDifficultyDirector.maxRotationSpeed + 1e-9),
      );
    });

    test('amplitude exists only for pendulum and oscillator', () {
      for (var s = 0; s <= 60; s++) {
        for (var seed = 0; seed < 10; seed++) {
          final c = director.next(s, Random(seed));
          final moving =
              c.kind == ObstacleKind.pendulum ||
              c.kind == ObstacleKind.oscillator;
          expect(c.amplitude != null, moving, reason: '$c');
          if (moving) expect(c.amplitude, greaterThan(0));
        }
      }
    });

    test('oscillator travel stays small enough for two to share a gap', () {
      for (var seed = 0; seed < 200; seed++) {
        final c = director.next(40, Random(seed));
        expect(c.kind, ObstacleKind.oscillator);
        expect(c.amplitude, inInclusiveRange(18, 30));
      }
    });
  });

  group('purity', () {
    test('same seed and same score sequence give identical spawns', () {
      final a = Random(4242);
      final b = Random(4242);
      for (var s = 0; s < 200; s++) {
        final x = director.next(s, a);
        final y = director.next(s, b);
        expect(x.toString(), y.toString());
        expect(x.kind, y.kind);
        expect(x.rotationSpeed, y.rotationSpeed);
        expect(x.segments, y.segments);
        expect(x.radius, y.radius);
        expect(x.gapAbovePrevious, y.gapAbovePrevious);
        expect(x.secondaryRotationSpeed, y.secondaryRotationSpeed);
        expect(x.amplitude, y.amplitude);
      }
    });

    test('rng consumption per spawn does not depend on the branch taken', () {
      // Solo-intro scores and mixed-pool scores must burn the same number of
      // draws, otherwise a replay desyncs the moment a kind unlocks.
      final solo = Random(11);
      director.next(6, solo);
      final mixed = Random(11);
      director.next(8, mixed);
      expect(solo.nextDouble(), mixed.nextDouble());
    });

    test('different seeds do produce different runs', () {
      final a = [for (var s = 0; s < 60; s++) director.next(s, Random(1))];
      final b = [for (var s = 0; s < 60; s++) director.next(s, Random(2))];
      expect(
        List.generate(60, (i) => a[i].toString()),
        isNot(List.generate(60, (i) => b[i].toString())),
      );
    });
  });
}
