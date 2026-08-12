import 'package:colorfun/game/effects/juice.dart';
import 'package:flutter_test/flutter_test.dart';

/// Shake is the one effect that can actively hurt the player — it moves the
/// camera, and the camera is how they read an approaching obstacle. So the
/// bounds matter more than the look.
void main() {
  group('ShakeController', () {
    test('is still until something asks for trauma', () {
      final shake = ShakeController();
      shake.update(1 / 60);
      expect(shake.offsetX, 0);
      expect(shake.offsetY, 0);
      expect(shake.isShaking, isFalse);
    });

    test('trauma is capped, so simultaneous events cannot stack', () {
      final shake = ShakeController();
      for (var i = 0; i < 20; i++) {
        shake.add(0.5);
      }
      expect(shake.trauma, 1.0);
    });

    test('decays to a full stop, and stays stopped', () {
      final shake = ShakeController();
      shake.add(1);
      for (var i = 0; i < 120; i++) {
        shake.update(1 / 60);
      }
      expect(shake.isShaking, isFalse);
      expect(shake.offsetX, 0);
      expect(shake.offsetY, 0);
    });

    test('never displaces further than the magnitude it is given', () {
      final shake = ShakeController();
      shake.add(1);
      for (var i = 0; i < 60; i++) {
        shake.update(1 / 60, magnitude: 14);
        expect(shake.offsetX.abs(), lessThanOrEqualTo(14));
        expect(shake.offsetY.abs(), lessThanOrEqualTo(14));
      }
    });

    test('falls off quadratically, so a small bump stays small', () {
      final big = ShakeController()..add(1.0);
      final small = ShakeController()..add(0.3);
      big.update(0);
      small.update(0);
      // Squared trauma: 0.3 of the trauma is under a tenth of the shake.
      expect(small.offsetX.abs(), lessThan(big.offsetX.abs() * 0.2));
    });

    test('reset drops everything immediately', () {
      final shake = ShakeController();
      shake.add(1);
      shake.update(1 / 60);
      shake.reset();
      expect(shake.trauma, 0);
      expect(shake.offsetX, 0);
      expect(shake.offsetY, 0);
    });

    test('is deterministic from its seed, so a replay shakes identically', () {
      final a = ShakeController(seed: 7)..add(1);
      final b = ShakeController(seed: 7)..add(1);
      for (var i = 0; i < 30; i++) {
        a.update(1 / 60);
        b.update(1 / 60);
        expect(a.offsetX, b.offsetX);
        expect(a.offsetY, b.offsetY);
      }
    });
  });
}
