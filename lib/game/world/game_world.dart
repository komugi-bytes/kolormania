import 'dart:math';
import 'dart:ui' show Color;

import 'package:flame/components.dart';

import '../../app/game_variant.dart';
import '../../logic/constants.dart';
import '../../logic/difficulty.dart';
import '../../logic/spawn_planner.dart';
import '../components/obstacles/obstacle.dart';
import '../components/pickups/color_switcher.dart';
import '../components/pickups/pickup.dart';
import '../components/pickups/star.dart';
import '../components/player.dart';
import '../components/trail.dart';
import '../color_switch_game.dart';
import '../effects/juice.dart';
import 'obstacle_factory.dart';

/// Turns a [SpawnConfig] into a mounted obstacle.
///
/// This is the seam between the game shell and the obstacle wave: the world
/// decides *where* and *when*, the director decides *how hard*, and this decides
/// *what*. Implementations must honour [SpawnConfig] exactly — they make no
/// balance decisions of their own — and must place the component at [position]
/// with [ObstacleComponent.segmentColors] already assigned.
///
/// [rng] is passed in rather than created so a run stays reproducible from a
/// single seed; implementations must not construct their own [Random].
abstract class ObstacleFactory {
  ObstacleComponent create(SpawnConfig config, Vector2 position, Random rng);
}

/// The play field: spawns, culls, scores and kills.
///
/// Coordinates are play-space units with **y increasing downwards**, so
/// climbing means y decreasing. Every "above/below" comparison in this file is
/// written against that, which is worth remembering before flipping a sign.
class GameWorld extends World with HasGameReference<ColorSwitchGame> {
  GameWorld({
    this.variant = GameVariant.colorFun,
    DifficultyDirector director = const ScoreDifficultyDirector(),
    SpawnPlanner planner = const SpawnPlanner(),
    ObstacleFactory obstacleFactory = const GameObstacleFactory(),
    Random? rng,
  }) : _director = director,
       _planner = planner,
       _factory = obstacleFactory,
       _rng = rng ?? Random();

  final DifficultyDirector _director;
  final GameVariant variant;
  final SpawnPlanner _planner;
  final ObstacleFactory _factory;
  Random _rng;

  // --- Camera framing ---

  /// Fraction of the screen height the ball is allowed to climb to before the
  /// camera starts rising. Below that line the camera holds still, which is
  /// what makes a short hop feel like a hop rather than a camera move.
  static const double _deadZoneTop = 0.40;

  /// Where the ball starts, as a fraction of the screen height. Low enough that
  /// the first obstacle is already on screen at the "tap to start" prompt.
  static const double _startHeightFraction = 0.70;

  /// How far above the top of the screen obstacles are built, and how far below
  /// it they are kept before being culled.
  static const double _spawnAhead = gameHeight;
  static const double _cullBehind = gameHeight * 0.5;

  double _cameraY = 0;
  double _startCameraY = 0;

  /// Metres-of-climb equivalent, always >= 0. Drives the background gradient.
  double get altitude => _startCameraY - _cameraY;

  /// Camera centre in world space. Exposed for tests: it must never increase
  /// during a run.
  double get cameraY => _cameraY;

  // --- Board ---

  Player? _player;

  /// The ball. Only valid between [resetRun] and [clearBoard]; the overlays that
  /// read it are only mounted in phases where the board exists.
  Player get player => _player!;

  bool get hasBoard => _player != null;

  Trail? _trail;

  final List<ObstacleComponent> _obstacles = [];

  /// Obstacles currently alive, in spawn order. Read-only view for the juice
  /// and obstacle waves.
  List<ObstacleComponent> get obstacles => List.unmodifiable(_obstacles);

  final List<PickupComponent> _pickups = [];

  /// Uncollected switchers and stars currently alive, in spawn order.
  List<PickupComponent> get pickups => List.unmodifiable(_pickups);

  /// Camera shake. Owned here because the world is what writes the camera
  /// position, so this is the only place the two can be composed without one
  /// overwriting the other.
  final ShakeController shake = ShakeController();

  double _nextObstacleY = 0;
  int _spawnedCount = 0;
  bool _starReadyForObstacle = false;

  // ---------------------------------------------------------------------------
  // Run lifecycle
  // ---------------------------------------------------------------------------

  /// Tears the board down. Used when leaving gameplay entirely (menu, shop).
  void clearBoard() {
    removeAll([...children]);
    _obstacles.clear();
    _pickups.clear();
    shake.reset();
    _player = null;
    _trail = null;
  }

  /// Builds a fresh board and reframes the camera. Safe to call repeatedly —
  /// a retry is exactly this plus a phase change, which is what keeps the
  /// death-to-playing path under a second.
  void resetRun({int? seed}) {
    clearBoard();

    if (seed != null) {
      _rng = Random(seed);
    }

    _cameraY = 0;
    _startCameraY = 0;
    _spawnedCount = 0;
    _starReadyForObstacle = false;

    final startY = gameHeight * (_startHeightFraction - 0.5);
    _nextObstacleY = startY;

    final trail = Trail(variant: variant);
    final player =
        Player(
            variant: variant,
            position: Vector2(gameWidth / 2, startY),
            colorIndex: _rng.nextInt(colorCount),
            rng: _rng,
          )
          ..trail = trail
          ..showColorSymbols = game.settings.colorSymbols;

    _trail = trail;
    _player = player;
    add(trail);
    add(player);

    applyEquippedSkin();
    _applyCamera();
    _spawnAheadOfCamera();
  }

  /// Re-reads the equipped skin from the progress repository. Called on run
  /// start and by the shop when the player equips something.
  void applyEquippedSkin() {
    final player = _player;
    if (player == null) {
      return;
    }
    player.skin = game.equippedSkin;
    player.trail = _trail;
  }

  /// Applies visual accessibility changes without rebuilding the active run.
  void applyAccessibilitySettings() {
    final enabled = game.settings.colorSymbols;
    _player?.showColorSymbols = enabled;
    for (final obstacle in _obstacles) {
      obstacle.showColorSymbols = enabled;
    }
    for (final pickup in _pickups.whereType<ColorSwitcher>()) {
      pickup.showColorSymbols = enabled;
    }
  }

  void applyPackShieldState() {
    _player?.packShieldActive = game.packShieldActive.value;
  }

  /// Puts the player back on a survivable board after a rewarded revive:
  /// obstacles near them are removed rather than the player being teleported to
  /// an arbitrary safe spot, so the run continues at the same altitude.
  void prepareRevive() {
    final player = _player;
    if (player == null) {
      return;
    }
    player.position.setValues(gameWidth / 2, _cameraY);
    player.velocityY = 0;
    _trail?.clear();

    _obstacles.removeWhere((obstacle) {
      final tooClose =
          (obstacle.position.y - player.position.y).abs() < gameHeight * 0.6;
      if (tooClose) {
        obstacle.removeFromParent();
      }
      return tooClose;
    });
    _spawnAheadOfCamera();
  }

  // ---------------------------------------------------------------------------
  // Frame
  // ---------------------------------------------------------------------------

  @override
  void update(double dt) {
    super.update(dt);
    if (_player == null) {
      return;
    }
    shake.update(dt);
    _applyCamera();
    _spawnAheadOfCamera();
    _cullBelowCamera();
    _scorePassedObstacles();
    // Before the death check: a pickup and an obstacle can be touched on the
    // same frame, and the colour the switcher just granted is the one the player
    // is entitled to be judged on.
    _collectPickups();
    _checkDeath();
  }

  /// Camera rises with the player and never descends.
  ///
  /// Enforced structurally — [_cameraY] is only ever assigned a *smaller* value
  /// — rather than by clamping after the fact, so no future edit can
  /// accidentally introduce a downward move.
  void _applyCamera() {
    final player = _player;
    if (player != null) {
      final ceiling = player.position.y + gameHeight * (0.5 - _deadZoneTop);
      if (ceiling < _cameraY) {
        _cameraY = ceiling;
      }
    }
    // Shake is added to the framing rather than folded into [_cameraY], so it
    // can never violate the "camera only ever rises" invariant above.
    game.camera.viewfinder.position = Vector2(
      gameWidth / 2 + shake.offsetX,
      _cameraY + shake.offsetY,
    );
  }

  double get _cameraTop => _cameraY - gameHeight / 2;

  void _spawnAheadOfCamera() {
    final horizon = _cameraTop - _spawnAhead;
    while (_nextObstacleY > horizon) {
      // The director is a pure function of (score, rng); the score it is asked
      // about is the score the player will be on when they reach this obstacle,
      // which is the number spawned so far — not the current score, since we
      // build a screen ahead.
      final config = _director.next(_spawnedCount, _rng);
      final plan = _planner.plan(
        config: config,
        previousObstacleY: _nextObstacleY,
      );
      _nextObstacleY = plan.obstacleY;
      _spawnedCount++;

      final position = Vector2(gameWidth / 2, plan.obstacleY);
      final obstacle = _factory.create(config, position, _rng);
      obstacle.showColorSymbols = game.settings.colorSymbols;
      _obstacles.add(obstacle);
      add(obstacle);

      onSpawn(plan);
    }
  }

  /// Mounts the two pickups guarding a freshly spawned obstacle.
  ///
  /// [SpawnPlan.switcherY] and [SpawnPlan.starY] are already fair by
  /// construction (docs/GAME_DESIGN.md §7), so this places them and derives
  /// nothing: the planner is the single source of truth for pickup positions and
  /// re-deriving them here is how the fairness rule quietly stops holding.
  void onSpawn(SpawnPlan plan) {
    _addPickup(
      ColorSwitcher(
        variant: variant,
        position: Vector2(gameWidth / 2, plan.switcherY),
      )..showColorSymbols = game.settings.colorSymbols,
    );
    _addPickup(
      Star(
        variant: variant,
        position: Vector2(gameWidth / 2, plan.starY),
        identityIndex: (_spawnedCount - 1) % colorCount,
      ),
    );
  }

  void _addPickup(PickupComponent pickup) {
    _pickups.add(pickup);
    add(pickup);
  }

  void _cullBelowCamera() {
    final floor = _cameraY + gameHeight / 2 + _cullBehind;
    _obstacles.removeWhere((obstacle) {
      final gone = obstacle.position.y - obstacle.halfHeight > floor;
      if (gone) {
        obstacle.removeFromParent();
      }
      return gone;
    });
    _pickups.removeWhere((pickup) {
      final gone = pickup.position.y - pickup.radius > floor;
      if (gone) {
        pickup.removeFromParent();
      }
      return gone;
    });
  }

  /// Takes every pickup the player is touching this frame.
  ///
  /// A pickup is removed the instant it is taken rather than being left mounted
  /// with a flag, so the list stays the live set and the sweep stays cheap. The
  /// `collected` latch still exists because the burst that replaces it is added
  /// asynchronously, and a second touch before the removal lands would otherwise
  /// double-credit.
  void _collectPickups() {
    final player = _player!;
    _pickups.removeWhere((pickup) {
      if (pickup.collected || !pickup.touches(player.position, playerRadius)) {
        return false;
      }
      pickup.collected = true;
      pickup.removeFromParent();
      switch (pickup.kind) {
        case PickupKind.colorSwitcher:
          collectSwitcher();
          _burst(pickup.position, variant.color(player.colorIndex));
        case PickupKind.star:
          final star = pickup as Star;
          collectStar(star.identityIndex);
          _burst(
            pickup.position,
            variant.color(star.identityIndex),
            count: 8,
            speed: 90,
          );
      }
      return true;
    });
  }

  void _burst(Vector2 at, Color color, {int count = 12, double speed = 130}) {
    add(
      Burst(
        // Copied: the pickup that owned this vector is on its way out.
        position: at.clone(),
        color: color,
        style: variant.config.particleStyle,
        count: count,
        speed: speed,
      ),
    );
    shake.add(0.18);
  }

  void _scorePassedObstacles() {
    final playerY = player.position.y;
    for (final obstacle in _obstacles) {
      if (!obstacle.cleared && playerY < obstacle.position.y) {
        // `cleared` is the single latch for both the score and the sound, which
        // is why it is set before either fires.
        obstacle.cleared = true;
        game.addScore(
          perfect: _starReadyForObstacle,
          precision:
              player.velocityY.abs() <=
              ColorSwitchGame.precisionVelocityThreshold,
        );
        _starReadyForObstacle = false;
      }
    }
  }

  void _checkDeath() {
    final player = _player!;

    // Falling out of the bottom of the screen.
    if (player.position.y - _cameraTop > fallDeathMargin) {
      if (game.consumeZenRecovery()) {
        prepareRevive();
        return;
      }
      game.reportDeath();
      return;
    }

    for (final obstacle in _obstacles) {
      // Cheap vertical reject before the angular maths.
      if ((obstacle.position.y - player.position.y).abs() >
          obstacle.halfHeight + playerRadius) {
        continue;
      }
      if (obstacle.kills(player.position, playerRadius, player.colorIndex)) {
        if (game.consumeZenRecovery()) {
          _deflectObstacle(obstacle);
          return;
        }
        if (game.consumePackShield()) {
          _deflectObstacle(obstacle);
          return;
        }
        game.reportDeath();
        return;
      }
    }
  }

  void _deflectObstacle(ObstacleComponent obstacle) {
    final at = Vector2(
      obstacle.position.x + obstacle.offsetX,
      obstacle.position.y + obstacle.offsetY,
    );
    _obstacles.remove(obstacle);
    obstacle.removeFromParent();
    _burst(at, variant.color(player.colorIndex), count: 20, speed: 170);
    shake.add(.35);
  }

  // ---------------------------------------------------------------------------
  // Collectible callbacks (called by the components the next wave adds)
  // ---------------------------------------------------------------------------

  /// The player touched a color switcher.
  void collectSwitcher() {
    player.changeColor();
    game.audio.switchColor();
    game.haptics.light();
  }

  /// The player touched a star.
  void collectStar([int? identityIndex]) {
    _starReadyForObstacle = true;
    game.addStar(identityIndex: identityIndex);
    game.haptics.light();
  }
}
