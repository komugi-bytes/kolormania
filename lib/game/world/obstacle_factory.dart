import 'dart:math';

import 'package:flame/components.dart';

import '../../logic/difficulty.dart';
import '../../app/game_variant.dart';
import '../components/obstacles/circle_ring.dart';
import '../components/obstacles/cross_bar.dart';
import '../components/obstacles/double_ring.dart';
import '../components/obstacles/obstacle.dart';
import '../components/obstacles/oscillating_ring.dart';
import '../components/obstacles/pendulum_ring.dart';
import '../components/obstacles/square_ring.dart';
import 'game_world.dart';

/// Maps every [ObstacleKind] onto its component.
///
/// The whole class is this one switch, and that is the point: it is the only
/// place in the codebase that knows which concrete type a kind means, so the
/// world stays ignorant of the obstacle catalogue and the catalogue stays
/// ignorant of spawning. The switch is exhaustive over the enum, so adding a
/// seventh family is a compile error here rather than a silent fallback at
/// runtime.
///
/// [rng] is threaded through from the world so a run replays identically from a
/// seed; no implementation may construct its own [Random].
class GameObstacleFactory implements ObstacleFactory {
  const GameObstacleFactory({this.variant = GameVariant.colorFun});

  final GameVariant variant;

  @override
  ObstacleComponent create(SpawnConfig config, Vector2 position, Random rng) {
    return switch (config.kind) {
      ObstacleKind.circleRing => CircleRing(
        config: config,
        position: position,
        rng: rng,
        variant: variant,
      ),
      ObstacleKind.crossBar => CrossBar(
        config: config,
        position: position,
        rng: rng,
        variant: variant,
      ),
      ObstacleKind.doubleRing => DoubleRing(
        config: config,
        position: position,
        rng: rng,
        variant: variant,
      ),
      ObstacleKind.squareRing => SquareRing(
        config: config,
        position: position,
        rng: rng,
        variant: variant,
      ),
      ObstacleKind.pendulum => PendulumRing(
        config: config,
        position: position,
        rng: rng,
        variant: variant,
      ),
      ObstacleKind.oscillator => OscillatingRing(
        config: config,
        position: position,
        rng: rng,
        variant: variant,
      ),
    };
  }
}
