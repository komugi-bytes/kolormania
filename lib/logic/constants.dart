/// Pure gameplay constants.
///
/// No Flutter and no Flame imports may ever be added to anything under
/// `lib/logic/` — this layer must stay runnable from a plain unit test with no
/// rendering surface. See docs/GAME_DESIGN.md §9.
library;

/// Virtual play space. The camera scales this to the real device size, so all
/// gameplay maths is expressed in these units and never in device pixels.
const double gameWidth = 400;
const double gameHeight = 800;

// --- Player ---
const double playerRadius = 10;
const double gravity = 648; // px/s^2
const double jumpImpulse = -390; // px/s, assigned to velocity (not added)

/// Apex ≈ 117px, time to apex ≈ 0.60s, max climb ≈ 195px/s. See design §8.

/// Death threshold: player has fallen this far below the camera top.
const double fallDeathMargin = gameHeight;

// --- Frame ---
/// Upper bound on a single simulation step, so returning from background does
/// not teleport the player through an obstacle.
const double maxFrameDt = 1 / 30;

// --- Colors ---
/// The logic layer speaks in color *indices* only. Mapping an index to an
/// actual `Color` is the presentation layer's job (`lib/app/palette.dart`).
const int colorCount = 4;

// --- Obstacles (baseline; the difficulty director varies these) ---
const double baseObstacleRadius = 70;
const double obstacleStrokeWidth = 15;
const double baseRotationSpeed = 0.45; // rad/s
const int baseSegmentCount = 4;
const double baseGap = 300; // vertical distance between consecutive obstacles

// --- Collectibles ---
const double colorSwitcherRadius = 15;
const double starRadius = 12;

/// Minimum distance a color switcher sits *before* the next obstacle, so the
/// player can read their new color and still have a full jump arc to react.
/// Do not lower this without re-playtesting — see design §7 fairness rule.
const double switcherLeadDistance = 110;

// --- Economy ---
const int starsPerPickup = 1;
const int maxRevivesPerRun = 1;
