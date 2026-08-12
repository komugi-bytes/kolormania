import 'package:flame/components.dart';

/// What taking a pickup does. The world switches on this rather than on the
/// concrete type, which keeps the collectible components free of any reference
/// back to the world.
enum PickupKind { colorSwitcher, star }

/// Base class for the two things the player can collect.
///
/// Pickups do not detect their own collection: the world sweeps them once per
/// frame in the same pass that tests the obstacles, so there is exactly one
/// place where "the player touched something" is decided and exactly one order
/// in which it happens. A component that removed itself on contact would race
/// that pass.
abstract class PickupComponent extends PositionComponent {
  PickupComponent({required super.position, required this.radius})
    : super(anchor: Anchor.center, priority: 5);

  /// Collection radius. Also the drawing scale — the two must agree, or the
  /// pickup is taken from somewhere the player was not touching.
  final double radius;

  PickupKind get kind;

  /// Latched by the world the frame it is taken, so a pickup that is still
  /// mounted while its collect animation plays cannot fire twice.
  bool collected = false;

  /// Seconds since spawn, for the idle animation. Pickups keep their own clock
  /// rather than sharing a global one so two of them never pulse in lockstep.
  double elapsed = 0;

  bool touches(Vector2 playerCenter, double playerRadius) {
    final dx = playerCenter.x - position.x;
    final dy = playerCenter.y - position.y;
    final reach = radius + playerRadius;
    return dx * dx + dy * dy <= reach * reach;
  }

  @override
  void update(double dt) => elapsed += dt;
}
