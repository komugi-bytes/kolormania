import 'dart:math';

import 'constants.dart';

/// Segment-based collision maths, shared by every obstacle kind.
///
/// Pure functions over doubles and color *indices* — no Flame types, no
/// `Color`, no `Offset`. Everything here is unit tested in
/// `test/logic/collision_test.dart`.

const double _tau = 2 * pi;

/// Normalises [angle] into `[0, 2π)`.
double normalizeAngle(double angle) {
  final a = angle % _tau;
  return a < 0 ? a + _tau : a;
}

/// Index of the segment covering the point at [worldAngle] on a shape divided
/// into [segments] equal arcs and rotated by [rotation] radians.
int segmentIndexAt(double worldAngle, double rotation, int segments) {
  assert(segments > 0);
  final local = normalizeAngle(worldAngle - rotation);
  return (local / (_tau / segments)).floor().clamp(0, segments - 1);
}

/// True iff a player circle of [playerRadius] whose centre lies [distance] from
/// the ring centre overlaps the ring's stroke band.
///
/// False both inside the hollow centre and fully outside the ring — the two
/// safe positions.
bool overlapsRingStroke({
  required double distance,
  required double ringRadius,
  required double strokeWidth,
  double playerRadius = playerRadius,
}) {
  final inner = ringRadius - strokeWidth / 2 - playerRadius;
  final outer = ringRadius + strokeWidth / 2 + playerRadius;
  return distance >= inner && distance <= outer;
}

/// Full hit test for a ring-shaped obstacle.
///
/// [dx]/[dy] are the player's position **relative to the obstacle centre**.
/// [segmentColors] holds one color index per arc, ordered from local angle 0
/// going counter-clockwise.
///
/// Returns true only when the player is touching the stroke *and* the segment
/// under them is a different color.
bool ringKills({
  required double dx,
  required double dy,
  required int playerColorIndex,
  required List<int> segmentColors,
  double ringRadius = baseObstacleRadius,
  double strokeWidth = obstacleStrokeWidth,
  double rotation = 0,
  double playerRadius = playerRadius,
}) {
  final distance = sqrt(dx * dx + dy * dy);
  if (!overlapsRingStroke(
    distance: distance,
    ringRadius: ringRadius,
    strokeWidth: strokeWidth,
    playerRadius: playerRadius,
  )) {
    return false;
  }
  final index = segmentIndexAt(atan2(dy, dx), rotation, segmentColors.length);
  return segmentColors[index] != playerColorIndex;
}

// ---------------------------------------------------------------------------
// Cross bar
// ---------------------------------------------------------------------------

/// Hit test for a cross/plus of [segmentColors.length] bars radiating from the
/// centre, each [armHalfWidth] thick and running from [armInnerRadius] out to
/// [armLength].
///
/// Arm `i` points along `rotation + i * 2π / n`, matching the ordering
/// [ringKills] uses for arcs. Each arm is treated as a capsule around its axis
/// segment: the true point-to-segment distance is used rather than an angular
/// sector test, because the arms are thick and an angular test collapses to
/// nonsense near the hub, where every arm is within a few pixels of the player.
///
/// The wedges between arms are empty, so a player sitting in one is safe
/// regardless of colour. A matching arm never kills, which is why the colour is
/// checked before the (more expensive) distance.
///
/// [armInnerRadius] defaults to 0, which makes the hub solid — every arm
/// converges on it, so a mismatched player dies there. The spawned obstacle
/// passes a positive value: the player climbs straight up the centre of the
/// column, so a solid hub would make the whole family impossible to pass, which
/// docs/GAME_DESIGN.md §6 forbids.
bool crossBarKills({
  required double dx,
  required double dy,
  required int playerColorIndex,
  required List<int> segmentColors,
  required double armLength,
  required double armHalfWidth,
  double armInnerRadius = 0,
  double rotation = 0,
  double playerRadius = playerRadius,
}) {
  final arms = segmentColors.length;
  assert(arms > 0);
  assert(armInnerRadius >= 0 && armInnerRadius < armLength);
  final reach = armHalfWidth + playerRadius;
  final step = _tau / arms;
  for (var i = 0; i < arms; i++) {
    if (segmentColors[i] == playerColorIndex) continue;
    final angle = rotation + i * step;
    final ax = cos(angle);
    final ay = sin(angle);
    if (_distanceToSpoke(
          dx,
          dy,
          armInnerRadius * ax,
          armInnerRadius * ay,
          armLength * ax,
          armLength * ay,
        ) <=
        reach) {
      return true;
    }
  }
  return false;
}

/// Distance from ([px], [py]) to the segment running from ([baseX], [baseY]) to
/// ([tipX], [tipY]).
double _distanceToSpoke(
  double px,
  double py,
  double baseX,
  double baseY,
  double tipX,
  double tipY,
) {
  final vx = tipX - baseX;
  final vy = tipY - baseY;
  final wx = px - baseX;
  final wy = py - baseY;
  final lengthSquared = vx * vx + vy * vy;
  if (lengthSquared == 0) return sqrt(wx * wx + wy * wy);
  final t = ((wx * vx + wy * vy) / lengthSquared).clamp(0.0, 1.0);
  final ox = wx - vx * t;
  final oy = wy - vy * t;
  return sqrt(ox * ox + oy * oy);
}

// ---------------------------------------------------------------------------
// Square frame
// ---------------------------------------------------------------------------

/// Hit test for a square frame whose four edges carry [segmentColors].
/// [halfSide] is half the outer side length.
///
/// The player is rotated into the square's local frame so the band test is
/// axis-aligned; the overlap itself is an exact circle-vs-band test built from
/// two square signed distance fields (outer and inner), so corners are neither
/// over- nor under-reported the way a Chebyshev-radius approximation would.
///
/// **Corner convention:** the touched edge is the one whose outward normal is
/// angularly closest to the player. A player sitting exactly on a corner
/// diagonal is a tie; it resolves to the edge with the *higher* index (the one
/// in the direction of increasing angle). Edge 0 is the edge whose outward
/// normal points along local +x, matching [ringKills]' `atan2(dy, dx)` frame.
bool squareFrameKills({
  required double dx,
  required double dy,
  required int playerColorIndex,
  required List<int> segmentColors,
  required double halfSide,
  double strokeWidth = obstacleStrokeWidth,
  double rotation = 0,
  double playerRadius = playerRadius,
}) {
  final edges = segmentColors.length;
  assert(edges > 0);

  final c = cos(rotation);
  final s = sin(rotation);
  final lx = dx * c + dy * s;
  final ly = -dx * s + dy * c;

  // Outside the outer square by more than the player radius: nothing to hit.
  if (_squareSignedDistance(lx, ly, halfSide) > playerRadius) return false;
  // Fully swallowed by the hollow centre: the safe pocket.
  final innerHalf = max(0.0, halfSide - strokeWidth);
  if (_squareSignedDistance(lx, ly, innerHalf) <= -playerRadius) return false;

  return segmentColors[_edgeIndexAt(atan2(ly, lx), edges)] != playerColorIndex;
}

/// Signed distance from ([x], [y]) to an origin-centred axis-aligned square of
/// half-side [half]. Negative inside, zero on the boundary.
double _squareSignedDistance(double x, double y, double half) {
  final qx = x.abs() - half;
  final qy = y.abs() - half;
  final ox = max(qx, 0.0);
  final oy = max(qy, 0.0);
  return sqrt(ox * ox + oy * oy) + min(max(qx, qy), 0.0);
}

/// Index of the edge whose outward normal is angularly closest to
/// [localAngle], for a frame of [edges] equal sides.
int _edgeIndexAt(double localAngle, int edges) {
  final sector = _tau / edges;
  return (normalizeAngle(localAngle + sector / 2) / sector).floor() % edges;
}
