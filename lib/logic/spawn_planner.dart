import 'dart:math';

import 'constants.dart';
import 'difficulty.dart';

/// Where one obstacle and its two pickups end up in world space.
///
/// The world climbs in **-y**, so "above" means a smaller y and "below" means a
/// larger one. Everything here is a y coordinate only; the x column is fixed by
/// the presentation layer.
class SpawnPlan {
  const SpawnPlan({
    required this.config,
    required this.obstacleY,
    required this.switcherY,
    required this.starY,
  });

  final SpawnConfig config;

  /// Centre of the obstacle.
  final double obstacleY;

  /// Centre of the colour switcher guarding this obstacle.
  final double switcherY;

  /// Centre of the star sitting in the gap.
  final double starY;

  /// How far below [obstacleY] the switcher sits. Never less than
  /// [switcherLeadDistance] — see [SpawnPlanner].
  double get switcherLead => switcherY - obstacleY;

  @override
  String toString() =>
      'SpawnPlan(${config.kind}, obstacle: $obstacleY, '
      'switcher: $switcherY, star: $starY)';
}

/// Turns a [SpawnConfig] into concrete y positions.
///
/// Stateless and pure so a whole run can be replayed from a seed alongside the
/// [DifficultyDirector] that produced the configs.
class SpawnPlanner {
  const SpawnPlanner();

  /// Fraction of the gap the switcher sits at, measured up from the previous
  /// obstacle... i.e. mid-gap. Chosen over "as late as legal" so the player
  /// reads the new colour with a whole jump arc to spare even at the 240px gap.
  static const double _switcherGapFraction = 0.5;

  /// Vertical breathing room a pickup keeps from the obstacle below it, so its
  /// glow never overlaps a rotating section and misleads the eye.
  static const double _pickupClearance = 40;

  /// Plans the obstacle described by [config], stacked above the obstacle
  /// centred at [previousObstacleY].
  ///
  /// Order of encounter, climbing: previous obstacle → star → switcher →
  /// this obstacle. The star is deliberately placed *below* the switcher so the
  /// final [switcherLeadDistance] of the approach is uninterrupted — the design
  /// §7 fairness rule is about reaction time, and a collectible in that window
  /// is exactly the distraction it exists to prevent.
  ///
  /// The fairness rule wins over every other placement preference: if the gap
  /// is ever tightened past the point where the switcher can both clear the
  /// previous obstacle and keep its lead, the lead is kept.
  SpawnPlan plan({
    required SpawnConfig config,
    required double previousObstacleY,
  }) {
    final obstacleY = previousObstacleY - config.gapAbovePrevious;

    final fairnessFloor = obstacleY + switcherLeadDistance;
    final clearOfPrevious = previousObstacleY - _pickupClearance;
    final mid = obstacleY + config.gapAbovePrevious * _switcherGapFraction;
    final switcherY = max(fairnessFloor, min(mid, clearOfPrevious));

    // Halfway between the switcher and the obstacle the player just cleared,
    // then pulled up if that would bury it in the previous obstacle.
    final starY = min((switcherY + previousObstacleY) / 2, clearOfPrevious);

    return SpawnPlan(
      config: config,
      obstacleY: obstacleY,
      switcherY: switcherY,
      starY: max(switcherY, starY),
    );
  }
}
