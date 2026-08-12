import 'dart:math';

import 'package:colorfun/logic/collision.dart';
import 'package:colorfun/logic/constants.dart';
import 'package:flutter_test/flutter_test.dart';

/// Four sections, one per palette colour, in index order.
const List<int> rainbow = [0, 1, 2, 3];

void main() {
  group('normalizeAngle', () {
    test('maps every input into [0, 2pi)', () {
      for (final a in [0.0, pi, -pi, 7 * pi, -7 * pi, 1e-9, -1e-9]) {
        final n = normalizeAngle(a);
        expect(n, greaterThanOrEqualTo(0));
        expect(n, lessThan(2 * pi));
        expect(sin(n), closeTo(sin(a), 1e-9));
        expect(cos(n), closeTo(cos(a), 1e-9));
      }
    });
  });

  group('segmentIndexAt', () {
    test('splits the circle into equal arcs starting at the rotation', () {
      expect(segmentIndexAt(0.1, 0, 4), 0);
      expect(segmentIndexAt(pi / 2 + 0.1, 0, 4), 1);
      expect(segmentIndexAt(pi + 0.1, 0, 4), 2);
      expect(segmentIndexAt(3 * pi / 2 + 0.1, 0, 4), 3);
    });

    test('rotation shifts which arc covers a fixed world angle', () {
      expect(segmentIndexAt(0.1, 0, 4), 0);
      expect(segmentIndexAt(0.1, pi / 2, 4), 3);
      expect(segmentIndexAt(0.1, pi, 4), 2);
    });

    test('stays in range for six segments across a full turn', () {
      for (var i = 0; i < 360; i++) {
        final index = segmentIndexAt(i * pi / 180, 0.7, 6);
        expect(index, inInclusiveRange(0, 5));
      }
    });
  });

  group('overlapsRingStroke', () {
    test('is false in the hollow centre and outside the ring', () {
      expect(
        overlapsRingStroke(distance: 0, ringRadius: 70, strokeWidth: 15),
        isFalse,
      );
      expect(
        overlapsRingStroke(distance: 200, ringRadius: 70, strokeWidth: 15),
        isFalse,
      );
    });

    test('accounts for the player radius on both edges of the band', () {
      // Band is 62.5..77.5; inflated by a 10px player to 52.5..87.5.
      expect(
        overlapsRingStroke(distance: 53, ringRadius: 70, strokeWidth: 15),
        isTrue,
      );
      expect(
        overlapsRingStroke(distance: 52, ringRadius: 70, strokeWidth: 15),
        isFalse,
      );
      expect(
        overlapsRingStroke(distance: 87, ringRadius: 70, strokeWidth: 15),
        isTrue,
      );
      expect(
        overlapsRingStroke(distance: 88, ringRadius: 70, strokeWidth: 15),
        isFalse,
      );
    });
  });

  group('ringKills', () {
    test('the hollow centre is safe for every colour', () {
      for (var c = 0; c < colorCount; c++) {
        expect(
          ringKills(dx: 0, dy: 0, playerColorIndex: c, segmentColors: rainbow),
          isFalse,
        );
      }
    });

    test('a matching arc lets the player through', () {
      expect(
        ringKills(dx: 70, dy: 0, playerColorIndex: 0, segmentColors: rainbow),
        isFalse,
      );
    });

    test('a mismatched arc kills', () {
      expect(
        ringKills(dx: 70, dy: 0, playerColorIndex: 1, segmentColors: rainbow),
        isTrue,
      );
    });

    test('far outside is safe', () {
      expect(
        ringKills(dx: 300, dy: 0, playerColorIndex: 1, segmentColors: rainbow),
        isFalse,
      );
    });

    test('rotation swaps which arc is under the player', () {
      // At angle 0 the arc is index 0 (colour 0) unrotated, index 3 at pi/2.
      expect(
        ringKills(dx: 70, dy: 0, playerColorIndex: 3, segmentColors: rainbow),
        isTrue,
      );
      expect(
        ringKills(
          dx: 70,
          dy: 0,
          playerColorIndex: 3,
          segmentColors: rainbow,
          rotation: pi / 2,
        ),
        isFalse,
      );
    });
  });

  group('crossBarKills', () {
    const arms = rainbow;
    const armLength = 70.0;
    const armHalfWidth = 8.0;

    bool hit(double dx, double dy, int color, {double rotation = 0}) =>
        crossBarKills(
          dx: dx,
          dy: dy,
          playerColorIndex: color,
          segmentColors: arms,
          armLength: armLength,
          armHalfWidth: armHalfWidth,
          rotation: rotation,
        );

    test('a gap between two arms is safe', () {
      // 45 degrees, halfway out: no arm axis is anywhere near.
      final d = 50 / sqrt2;
      expect(hit(d, d, 0), isFalse);
      expect(hit(d, d, 1), isFalse);
      expect(hit(d, d, 2), isFalse);
      expect(hit(d, d, 3), isFalse);
    });

    test('sitting on a matching arm is safe', () {
      // Arm 0 lies along +x and carries colour 0.
      expect(hit(50, 0, 0), isFalse);
    });

    test('sitting on a mismatched arm kills', () {
      expect(hit(50, 0, 1), isTrue);
      expect(hit(0, 50, 2), isTrue); // arm 1 (+y) carries colour 1
    });

    test('far outside the cross is safe for every colour', () {
      for (var c = 0; c < colorCount; c++) {
        expect(hit(300, 300, c), isFalse);
        expect(hit(armLength + armHalfWidth + playerRadius + 1, 0, c), isFalse);
      }
    });

    test('rotation shifts which arm the player is on', () {
      // Unrotated, +x is arm 0 (colour 0) so a colour-0 player passes.
      expect(hit(50, 0, 0), isFalse);
      // Rotated a quarter turn, arm 3 (colour 3) now lies along +x.
      expect(hit(50, 0, 0, rotation: pi / 2), isTrue);
      expect(hit(50, 0, 3, rotation: pi / 2), isFalse);
    });

    test('the hub is solid: every arm converges there', () {
      // At the centre the player touches all four arms, so any colour it does
      // not match is fatal.
      expect(hit(0, 0, 0), isTrue);
    });

    test('near the hub an angular test would be wrong; distance is not', () {
      // 6px off-axis at radius 12: angularly this is ~26 degrees away from the
      // arm axis, well inside the neighbouring 90-degree sector, yet the thick
      // arm plus the player radius genuinely overlaps.
      expect(hit(12, 6, 1), isTrue);
      // Same angular offset far out is still a real overlap for the same
      // reason - the arm is a band, not a ray.
      expect(hit(60, 6, 1), isTrue);
      // Beyond half-width + player radius it clears.
      expect(hit(60, armHalfWidth + playerRadius + 0.5, 1), isFalse);
    });

    test('an arm is bounded by its length, not infinite', () {
      // Straight out along +x past the tip, but only just: the capsule cap
      // still reaches, one pixel further it does not.
      expect(hit(armLength + armHalfWidth + playerRadius - 1, 0, 1), isTrue);
      expect(hit(armLength + armHalfWidth + playerRadius + 1, 0, 1), isFalse);
    });

    test('supports arm counts other than four', () {
      const six = [0, 1, 2, 3, 0, 1];
      expect(
        crossBarKills(
          dx: 50,
          dy: 0,
          playerColorIndex: 0,
          segmentColors: six,
          armLength: armLength,
          armHalfWidth: armHalfWidth,
        ),
        isFalse,
      );
      // Arm 1 sits at 60 degrees for a six-armed cross.
      expect(
        crossBarKills(
          dx: 50 * cos(pi / 3),
          dy: 50 * sin(pi / 3),
          playerColorIndex: 0,
          segmentColors: six,
          armLength: armLength,
          armHalfWidth: armHalfWidth,
        ),
        isTrue,
      );
    });
  });

  group('crossBarKills with a hollow hub', () {
    const arms = rainbow;
    const armLength = 70.0;
    const armHalfWidth = 8.0;
    const hub = 26.0;

    bool hit(double dx, double dy, int color, {double rotation = 0}) =>
        crossBarKills(
          dx: dx,
          dy: dy,
          playerColorIndex: color,
          segmentColors: arms,
          armLength: armLength,
          armHalfWidth: armHalfWidth,
          armInnerRadius: hub,
          rotation: rotation,
        );

    test('the hub is open for every colour', () {
      // The whole reason the parameter exists: the player climbs the centre of
      // the column, so a solid hub is a wall nobody can pass.
      for (var c = 0; c < colorCount; c++) {
        expect(hit(0, 0, c), isFalse);
      }
    });

    test('the arms still kill outside the hub', () {
      expect(hit(50, 0, 1), isTrue);
      expect(hit(50, 0, 0), isFalse);
    });

    test('the opening ends where the arm begins', () {
      // Reach is armHalfWidth + playerRadius = 18 from the arm's inner cap.
      expect(hit(hub - 18 - 0.5, 0, 1), isFalse);
      expect(hit(hub - 18 + 0.5, 0, 1), isTrue);
    });

    test('an arm is still bounded at its far end', () {
      expect(hit(armLength + armHalfWidth + playerRadius - 1, 0, 1), isTrue);
      expect(hit(armLength + armHalfWidth + playerRadius + 1, 0, 1), isFalse);
    });

    test('rotating the shape and the player together changes nothing', () {
      final rng = Random(4242);
      for (var i = 0; i < 300; i++) {
        final dx = rng.nextDouble() * 240 - 120;
        final dy = rng.nextDouble() * 240 - 120;
        final color = rng.nextInt(colorCount);
        final theta = rng.nextDouble() * 2 * pi;
        expect(
          hit(
            dx * cos(theta) - dy * sin(theta),
            dx * sin(theta) + dy * cos(theta),
            color,
            rotation: theta,
          ),
          hit(dx, dy, color),
          reason: 'sample $i',
        );
      }
    });

    test('a zero inner radius is the old solid-hub behaviour', () {
      expect(
        crossBarKills(
          dx: 0,
          dy: 0,
          playerColorIndex: 0,
          segmentColors: arms,
          armLength: armLength,
          armHalfWidth: armHalfWidth,
          armInnerRadius: 0,
        ),
        isTrue,
      );
    });

    test('a vertical climb up the centre survives at every rotation', () {
      // The obstacle and the player share an x column, so this is the only path
      // through a cross bar that actually exists.
      final rng = Random(555);
      for (var trial = 0; trial < 40; trial++) {
        final rotation = rng.nextDouble() * 2 * pi;
        final colors = [
          rng.nextInt(colorCount),
          rng.nextInt(colorCount),
          rng.nextInt(colorCount),
          rng.nextInt(colorCount),
        ];
        final player = rng.nextInt(colorCount);
        expect(
          crossBarKills(
            dx: 0,
            dy: 0,
            playerColorIndex: player,
            segmentColors: colors,
            armLength: armLength,
            armHalfWidth: armHalfWidth,
            armInnerRadius: hub,
            rotation: rotation,
          ),
          isFalse,
          reason: 'trial $trial',
        );
      }
    });
  });

  group('squareFrameKills', () {
    const edges = rainbow;
    const halfSide = 70.0;
    const stroke = 15.0;

    bool hit(double dx, double dy, int color, {double rotation = 0}) =>
        squareFrameKills(
          dx: dx,
          dy: dy,
          playerColorIndex: color,
          segmentColors: edges,
          halfSide: halfSide,
          strokeWidth: stroke,
          rotation: rotation,
        );

    test('the hollow centre is safe for every colour', () {
      for (var c = 0; c < colorCount; c++) {
        expect(hit(0, 0, c), isFalse);
      }
    });

    test('far outside is safe for every colour', () {
      for (var c = 0; c < colorCount; c++) {
        expect(hit(300, 0, c), isFalse);
        expect(hit(0, -300, c), isFalse);
      }
    });

    test('the inner pocket is safe right up to the band', () {
      // Inner half-side is 55; a 10px player clears while its centre is below
      // 45 and touches from 45 onwards.
      expect(hit(44, 0, 1), isFalse);
      expect(hit(46, 0, 1), isTrue);
    });

    test('the outer edge stops mattering past halfSide + playerRadius', () {
      expect(hit(halfSide + playerRadius - 1, 0, 1), isTrue);
      expect(hit(halfSide + playerRadius + 1, 0, 1), isFalse);
    });

    test('a matching edge lets the player through', () {
      expect(hit(halfSide - stroke / 2, 0, 0), isFalse); // +x edge, colour 0
      expect(hit(0, halfSide - stroke / 2, 1), isFalse); // +y edge, colour 1
      expect(hit(-(halfSide - stroke / 2), 0, 2), isFalse);
      expect(hit(0, -(halfSide - stroke / 2), 3), isFalse);
    });

    test('a mismatched edge kills', () {
      expect(hit(halfSide - stroke / 2, 0, 1), isTrue);
      expect(hit(0, halfSide - stroke / 2, 0), isTrue);
    });

    test('rotation shifts which edge the player is on', () {
      expect(hit(halfSide - stroke / 2, 0, 0), isFalse);
      // A quarter turn brings edge 3 round to +x.
      expect(hit(halfSide - stroke / 2, 0, 0, rotation: pi / 2), isTrue);
      expect(hit(halfSide - stroke / 2, 0, 3, rotation: pi / 2), isFalse);
    });

    test('a corner resolves to the higher-indexed edge', () {
      // Exactly on the +x/+y diagonal: the tie goes counter-clockwise, so the
      // player is on edge 1 and only colour 1 survives.
      final d = halfSide - stroke / 2;
      expect(hit(d, d, 1), isFalse);
      expect(hit(d, d, 0), isTrue);
    });

    test('diagonal approach outside the corner is measured exactly', () {
      // A Chebyshev band test would report a hit anywhere inside
      // max(|x|,|y|) <= halfSide + playerRadius; the true circle-vs-square
      // test does not, because the corner is sqrt(2) further away.
      const justOut = halfSide + playerRadius - 1;
      expect(hit(justOut, justOut, 1), isFalse);
      // Straight along the diagonal the corner is reachable, though.
      const onCorner = halfSide + playerRadius / sqrt2 - 1;
      expect(hit(onCorner, onCorner, 0), isTrue);
    });

    test('a stroke wider than the half-side makes a solid square', () {
      expect(
        squareFrameKills(
          dx: 0,
          dy: 0,
          playerColorIndex: 1,
          segmentColors: edges,
          halfSide: 40,
          strokeWidth: 60,
        ),
        isTrue,
      );
    });
  });

  group('rotational invariance', () {
    test('rotating the shape and the player together changes nothing', () {
      final rng = Random(20260727);
      for (var i = 0; i < 400; i++) {
        final dx = rng.nextDouble() * 240 - 120;
        final dy = rng.nextDouble() * 240 - 120;
        final color = rng.nextInt(colorCount);
        final theta = rng.nextDouble() * 2 * pi;
        final rx = dx * cos(theta) - dy * sin(theta);
        final ry = dx * sin(theta) + dy * cos(theta);

        expect(
          squareFrameKills(
            dx: rx,
            dy: ry,
            playerColorIndex: color,
            segmentColors: rainbow,
            halfSide: 70,
            rotation: theta,
          ),
          squareFrameKills(
            dx: dx,
            dy: dy,
            playerColorIndex: color,
            segmentColors: rainbow,
            halfSide: 70,
          ),
          reason: 'square, sample $i',
        );

        expect(
          crossBarKills(
            dx: rx,
            dy: ry,
            playerColorIndex: color,
            segmentColors: rainbow,
            armLength: 70,
            armHalfWidth: 8,
            rotation: theta,
          ),
          crossBarKills(
            dx: dx,
            dy: dy,
            playerColorIndex: color,
            segmentColors: rainbow,
            armLength: 70,
            armHalfWidth: 8,
          ),
          reason: 'cross, sample $i',
        );
      }
    });

    test('a single-colour obstacle is passable by that colour anywhere', () {
      const solid = [2, 2, 2, 2];
      final rng = Random(7);
      for (var i = 0; i < 200; i++) {
        final dx = rng.nextDouble() * 200 - 100;
        final dy = rng.nextDouble() * 200 - 100;
        expect(
          crossBarKills(
            dx: dx,
            dy: dy,
            playerColorIndex: 2,
            segmentColors: solid,
            armLength: 70,
            armHalfWidth: 8,
          ),
          isFalse,
        );
        expect(
          squareFrameKills(
            dx: dx,
            dy: dy,
            playerColorIndex: 2,
            segmentColors: solid,
            halfSide: 70,
          ),
          isFalse,
        );
      }
    });
  });

  group('every obstacle leaves a reachable safe corridor', () {
    // The design rule: no configuration may be impossible. For a cross the
    // wedges between arms are always open; for a square and a ring the hollow
    // centre always is. Sweep the player straight up the centre column.
    test('a vertical pass through the centre never kills', () {
      final rng = Random(99);
      for (var trial = 0; trial < 50; trial++) {
        final rotation = rng.nextDouble() * 2 * pi;
        final colors = [
          rng.nextInt(colorCount),
          rng.nextInt(colorCount),
          rng.nextInt(colorCount),
          rng.nextInt(colorCount),
        ];
        final player = rng.nextInt(colorCount);
        expect(
          ringKills(
            dx: 0,
            dy: 0,
            playerColorIndex: player,
            segmentColors: colors,
            rotation: rotation,
          ),
          isFalse,
        );
        expect(
          squareFrameKills(
            dx: 0,
            dy: 0,
            playerColorIndex: player,
            segmentColors: colors,
            halfSide: 70,
            rotation: rotation,
          ),
          isFalse,
        );
      }
    });

    test('a cross always has an open wedge at mid-radius', () {
      final rng = Random(1234);
      for (var trial = 0; trial < 50; trial++) {
        final rotation = rng.nextDouble() * 2 * pi;
        final colors = [
          rng.nextInt(colorCount),
          rng.nextInt(colorCount),
          rng.nextInt(colorCount),
          rng.nextInt(colorCount),
        ];
        final player = rng.nextInt(colorCount);
        // The wedge bisector between arm 0 and arm 1.
        final theta = rotation + pi / 4;
        expect(
          crossBarKills(
            dx: 45 * cos(theta),
            dy: 45 * sin(theta),
            playerColorIndex: player,
            segmentColors: colors,
            armLength: 70,
            armHalfWidth: 8,
            rotation: rotation,
          ),
          isFalse,
          reason: 'trial $trial',
        );
      }
    });
  });
}
