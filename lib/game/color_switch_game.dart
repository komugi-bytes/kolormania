import 'dart:async';
import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../app/haptics.dart';
import '../app/game_variant.dart';
import '../audio/audio_controller.dart';
import '../data/ad_service.dart';
import '../data/progress_repository.dart';
import '../data/settings_repository.dart';
import '../data/skins.dart';
import '../logic/constants.dart';
import '../logic/difficulty.dart';
import '../logic/daily_challenge.dart';
import '../logic/spawn_planner.dart';
import '../progression/progression_catalog.dart';
import '../progression/progression_content.dart';
import '../progression/progression_engine.dart';
import 'capped_fixed_resolution_viewport.dart';
import 'game_phase.dart';
import 'world/background.dart';
import 'world/game_world.dart';
import 'world/obstacle_factory.dart';

/// The single [FlameGame] the whole app runs on.
///
/// Every screen in docs/GAME_DESIGN.md §5 is an overlay over this one instance,
/// so this class is the seam between the game and all eight of them. The public
/// methods below are the *entire* vocabulary the UI needs: the overlays never
/// touch the world, the camera or a component directly.
///
/// All collaborators are injected. Nothing here constructs an
/// [AudioController], a repository or an [AdService], which is what lets the
/// shell tests run with in-memory fakes and no plugins.
class ColorSwitchGame extends FlameGame<GameWorld>
    with TapDetector, KeyboardEvents {
  ColorSwitchGame({
    this.variant = GameVariant.colorFun,
    required this.audio,
    required this.progress,
    required this.settings,
    required this.ads,
    this.haptics = const NullHaptics(),
    DifficultyDirector? director,
    SpawnPlanner planner = const SpawnPlanner(),
    ObstacleFactory? obstacleFactory,
    Random? rng,
  }) : super(
         world: GameWorld(
           variant: variant,
           director:
               director ??
               switch (variant) {
                 GameVariant.colorFun => const ColorFunDifficultyDirector(),
                 GameVariant.fruitFun => const FruitFunDifficultyDirector(),
                 GameVariant.shapeFun => const ShapeFunDifficultyDirector(),
                 GameVariant.candyFun => const CandyFunDifficultyDirector(),
                 GameVariant.animalFun => const AnimalFunDifficultyDirector(),
                 GameVariant.gemFun => const GemFunDifficultyDirector(),
                 GameVariant.spaceFun => const SpaceFunDifficultyDirector(),
               },
           planner: planner,
           obstacleFactory:
               obstacleFactory ?? GameObstacleFactory(variant: variant),
           rng: rng,
         ),
         // Fixed virtual resolution: all gameplay maths is in play-space units
         // and the camera letterboxes it onto whatever the device is. There is
         // no manual `* scale` anywhere in this codebase as a result.
         camera: CameraComponent(
           viewport: CappedFixedResolutionViewport(
             resolution: Vector2(gameWidth, gameHeight),
           ),
         ),
       );

  final AudioController audio;
  final GameVariant variant;
  final ProgressRepository progress;
  final SettingsRepository settings;
  final AdService ads;

  /// Defaults to the no-op implementation so the game is constructible in a
  /// test with no platform channels; the composition root injects the real one.
  final Haptics haptics;

  /// The responsive app shell owns the full-window backdrop. World components
  /// still paint the portrait arena, while transparent letterbox areas reveal
  /// flavor scenery on tablets and desktop instead of opaque black bars.
  @override
  Color backgroundColor() => const Color(0x00000000);

  // ---------------------------------------------------------------------------
  // Observable state — overlays listen, they never poll.
  // ---------------------------------------------------------------------------

  /// Drives which overlays are mounted and whether the simulation steps.
  /// Overlays should listen to this rather than reading [phase] in `build`.
  final ValueNotifier<GamePhase> phaseNotifier = ValueNotifier(
    GamePhase.loading,
  );

  GamePhase get phase => phaseNotifier.value;

  final ValueNotifier<int> score = ValueNotifier(0);
  final ValueNotifier<int> starsThisRun = ValueNotifier(0);
  final ValueNotifier<bool> reviveUsed = ValueNotifier(false);
  final ValueNotifier<int> combo = ValueNotifier(0);
  final ValueNotifier<int> multiplier = ValueNotifier(1);
  final ValueNotifier<int> obstaclesCleared = ValueNotifier(0);
  final ValueNotifier<int> perfectPasses = ValueNotifier(0);
  final ValueNotifier<int> maxCombo = ValueNotifier(0);
  final ValueNotifier<bool> isDailyChallenge = ValueNotifier(false);
  final ValueNotifier<int> harvestMask = ValueNotifier(0);
  final ValueNotifier<int> fruitsCollected = ValueNotifier(0);
  final ValueNotifier<int> basketsCompleted = ValueNotifier(0);
  final ValueNotifier<int> precisionChain = ValueNotifier(0);
  final ValueNotifier<int> precisionPasses = ValueNotifier(0);
  final ValueNotifier<int> blueprintsCompleted = ValueNotifier(0);
  final ValueNotifier<int> maxPrecisionChain = ValueNotifier(0);
  final ValueNotifier<int> sugarCharge = ValueNotifier(0);
  final ValueNotifier<int> sugarRushRemaining = ValueNotifier(0);
  final ValueNotifier<int> sugarRushActivations = ValueNotifier(0);
  final ValueNotifier<int> sugarRushClears = ValueNotifier(0);
  final ValueNotifier<int> packShieldCharge = ValueNotifier(0);
  final ValueNotifier<bool> packShieldActive = ValueNotifier(false);
  final ValueNotifier<int> packShieldsEarned = ValueNotifier(0);
  final ValueNotifier<int> packRescues = ValueNotifier(0);
  final ValueNotifier<int> crystalChain = ValueNotifier(0);
  final ValueNotifier<int> polishedGems = ValueNotifier(0);
  final ValueNotifier<int> crystalCrownsForged = ValueNotifier(0);
  final ValueNotifier<int> maxCrystalChain = ValueNotifier(0);
  final ValueNotifier<int> orbitCadence = ValueNotifier(0);
  final ValueNotifier<int> gravityAssists = ValueNotifier(0);
  final ValueNotifier<int> orbitsCompleted = ValueNotifier(0);
  final ValueNotifier<int> maxOrbitCadence = ValueNotifier(0);
  final ValueNotifier<GameMode> activeMode = ValueNotifier(GameMode.classic);
  final ValueNotifier<double> sprintSecondsRemaining = ValueNotifier(60);
  final ValueNotifier<int> zenRecoveriesRemaining = ValueNotifier(3);
  final ValueNotifier<int> progressionRevision = ValueNotifier(0);
  final ValueNotifier<RunProgressResult?> lastRunProgress = ValueNotifier(null);

  Future<void> _bankQueue = Future<void>.value();
  final Map<int, _BankedRunTotals> _bankedRuns = {};
  final Map<int, RunProgressResult> _runProgressResults = {};
  final Set<int> _runsWithNewBest = {};
  int _runSerial = 0;

  static const int harvestBasketSize = 4;
  static const int harvestBasketBonus = 4;
  static const int precisionBlueprintSize = 3;
  static const int precisionBlueprintBonus = 2;
  static const double precisionVelocityThreshold = 120;
  static const int sugarRushChargeSize = 4;
  static const int sugarRushDuration = 3;
  static const int packShieldChargeSize = 3;
  static const int packRescueBonus = 2;
  static const int crystalForgeSize = 4;
  static const int crystalForgeBonus = 4;
  static const int orbitCadenceSize = 3;
  static const int orbitBonus = 3;

  bool _spaceRunLaunched = false;

  DailyChallenge? activeDailyChallenge;

  /// Set when the run's score beats the stored best; drives the "NEW BEST"
  /// state on the game over screen.
  final ValueNotifier<bool> isNewBest = ValueNotifier(false);

  /// The skin the ball renders with. Resolved through [skinById], which falls
  /// back to [defaultSkin] for an id an older save refers to but this build no
  /// longer ships.
  Skin get equippedSkin => skinById(progress.equippedSkin);

  // ---------------------------------------------------------------------------
  // Setup
  // ---------------------------------------------------------------------------

  @override
  Future<void> onLoad() async {
    camera.backdrop.add(Background(variant: variant));
    applyAudioSettings();
  }

  @override
  void onMount() {
    super.onMount();
    _syncOverlays();
  }

  @override
  void onRemove() {
    phaseNotifier.dispose();
    score.dispose();
    starsThisRun.dispose();
    reviveUsed.dispose();
    combo.dispose();
    multiplier.dispose();
    obstaclesCleared.dispose();
    perfectPasses.dispose();
    maxCombo.dispose();
    isDailyChallenge.dispose();
    harvestMask.dispose();
    fruitsCollected.dispose();
    basketsCompleted.dispose();
    precisionChain.dispose();
    precisionPasses.dispose();
    blueprintsCompleted.dispose();
    maxPrecisionChain.dispose();
    sugarCharge.dispose();
    sugarRushRemaining.dispose();
    sugarRushActivations.dispose();
    sugarRushClears.dispose();
    packShieldCharge.dispose();
    packShieldActive.dispose();
    packShieldsEarned.dispose();
    packRescues.dispose();
    crystalChain.dispose();
    polishedGems.dispose();
    crystalCrownsForged.dispose();
    maxCrystalChain.dispose();
    orbitCadence.dispose();
    gravityAssists.dispose();
    orbitsCompleted.dispose();
    maxOrbitCadence.dispose();
    activeMode.dispose();
    sprintSecondsRemaining.dispose();
    zenRecoveriesRemaining.dispose();
    progressionRevision.dispose();
    lastRunProgress.dispose();
    isNewBest.dispose();
    super.onRemove();
  }

  // ---------------------------------------------------------------------------
  // Frame
  // ---------------------------------------------------------------------------

  /// Steps the tree only while the phase simulates.
  ///
  /// Pause is a real stop, not `dt * 0`: nothing downstream is called at all,
  /// so no effect, animation or particle can drift while the game is paused.
  /// Lifecycle events are still drained, otherwise components added or removed
  /// during a pause (a game-over burst, a rebuilt board) would never mount.
  @override
  void updateTree(double dt) {
    processLifecycleEvents();
    if (!phase.simulates) {
      return;
    }
    // Clamped once, here, so every component downstream sees a step that cannot
    // teleport the ball through an obstacle after a stall.
    final step = dt > maxFrameDt ? maxFrameDt : dt;
    for (final component in children) {
      component.updateTree(step);
    }
    if (activeMode.value == GameMode.sprint && phase == GamePhase.playing) {
      sprintSecondsRemaining.value = max(0, sprintSecondsRemaining.value - dt);
      if (sprintSecondsRemaining.value <= 0) reportDeath();
    }
  }

  @override
  void onTap() => handleTap();

  /// Desktop controls mirror the single tap vocabulary and the most useful
  /// overlay actions. Key repeats are ignored so holding Space cannot turn the
  /// game into an unintended auto-jumper.
  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.keyW ||
        key == LogicalKeyboardKey.arrowUp) {
      handleTap();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      _handleEscapeKey();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      _handleEnterKey();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _handleEscapeKey() {
    switch (phase) {
      case GamePhase.playing:
        pause();
      case GamePhase.paused:
        resume();
      case GamePhase.ready:
      case GamePhase.dead:
      case GamePhase.howTo:
      case GamePhase.shop:
      case GamePhase.settings:
      case GamePhase.progression:
      case GamePhase.modeSelect:
        toMenu();
      case GamePhase.loading:
      case GamePhase.menu:
        break;
    }
  }

  void _handleEnterKey() {
    switch (phase) {
      case GamePhase.menu:
        startRun();
      case GamePhase.paused:
        resume();
      case GamePhase.dead:
        retry();
      case GamePhase.loading:
      case GamePhase.howTo:
      case GamePhase.ready:
      case GamePhase.playing:
      case GamePhase.shop:
      case GamePhase.settings:
      case GamePhase.progression:
      case GamePhase.modeSelect:
        break;
    }
  }

  /// The game's only input. Starts the run on the first tap, jumps after that.
  void handleTap() {
    switch (phase) {
      case GamePhase.ready:
        _setPhase(GamePhase.playing);
        _jump();
      case GamePhase.playing:
        _jump();
      case GamePhase.loading:
      case GamePhase.menu:
      case GamePhase.howTo:
      case GamePhase.paused:
      case GamePhase.dead:
      case GamePhase.shop:
      case GamePhase.settings:
      case GamePhase.progression:
      case GamePhase.modeSelect:
        break;
    }
  }

  void _jump() {
    _recordOrbitCadenceJump();
    world.player.jump();
    audio.jump();
    haptics.light();
  }

  // ---------------------------------------------------------------------------
  // Public API for the overlays
  // ---------------------------------------------------------------------------

  /// Leaves the loading screen. The bootstrap has already warmed the
  /// repositories and audio by the time this is called, so it is a pure state
  /// change — the menu appears instantly.
  void finishLoading() =>
      _setPhase(settings.hasSeenTutorial ? GamePhase.menu : GamePhase.howTo);

  /// Builds a fresh board and waits for the first tap.
  ///
  /// Also the retry path, which is why it must stay allocation-light: menu to
  /// gameplay has a 300ms budget and death to gameplay a 1s one.
  void startRun() => _startRun(mode: GameMode.classic);

  /// Opens the mode picker. Classic remains available from level one; the
  /// picker communicates the other journey unlocks without hiding them.
  void toModeSelect() => _setPhase(GamePhase.modeSelect);

  void startMode(GameMode mode) {
    if (!isModeUnlocked(mode)) return;
    _startRun(mode: mode);
  }

  bool isModeUnlocked(GameMode mode) =>
      progress.progressSnapshot.playerLevel >= modeUnlockLevel(mode);

  static int modeUnlockLevel(GameMode mode) => switch (mode) {
    GameMode.classic => 1,
    GameMode.sprint => 3,
    GameMode.precision => 6,
    GameMode.zen => 9,
    GameMode.oneLife => 12,
  };

  /// Starts today's deterministic Color Fun course.
  void startDailyChallenge() {
    if (!variant.config.dailyChallengeEnabled) {
      startRun();
      return;
    }
    final challenge = DailyChallenge.today();
    _startRun(challenge: challenge, mode: GameMode.classic);
  }

  void _startRun({DailyChallenge? challenge, GameMode? mode}) {
    _runSerial++;
    _bankedRuns.removeWhere((runId, _) => runId != _runSerial);
    _runProgressResults.removeWhere((runId, _) => runId != _runSerial);
    _runsWithNewBest.removeWhere((runId) => runId != _runSerial);
    if (mode != null) activeMode.value = mode;
    score.value = 0;
    starsThisRun.value = 0;
    reviveUsed.value = false;
    isNewBest.value = false;
    combo.value = 0;
    multiplier.value = 1;
    obstaclesCleared.value = 0;
    perfectPasses.value = 0;
    maxCombo.value = 0;
    harvestMask.value = 0;
    fruitsCollected.value = 0;
    basketsCompleted.value = 0;
    precisionChain.value = 0;
    precisionPasses.value = 0;
    blueprintsCompleted.value = 0;
    maxPrecisionChain.value = 0;
    sugarCharge.value = 0;
    sugarRushRemaining.value = 0;
    sugarRushActivations.value = 0;
    sugarRushClears.value = 0;
    packShieldCharge.value = 0;
    packShieldActive.value = false;
    packShieldsEarned.value = 0;
    packRescues.value = 0;
    crystalChain.value = 0;
    polishedGems.value = 0;
    crystalCrownsForged.value = 0;
    maxCrystalChain.value = 0;
    orbitCadence.value = 0;
    gravityAssists.value = 0;
    orbitsCompleted.value = 0;
    maxOrbitCadence.value = 0;
    _spaceRunLaunched = false;
    sprintSecondsRemaining.value = 60;
    zenRecoveriesRemaining.value = 3;
    lastRunProgress.value = null;
    activeDailyChallenge = challenge;
    isDailyChallenge.value = challenge != null;
    world.resetRun(seed: challenge?.seed);
    _setPhase(GamePhase.ready);
    // Resets the jump pitch ladder and lifts the death duck. Not on the
    // `AudioController` contract (§9), which is why it is reached for by type
    // rather than declared — the null implementation has nothing to reset.
    if (audio is FlameAudioController) {
      (audio as FlameAudioController).startRun();
    }
    unawaited(audio.startBgm());
  }

  /// Retry from the game over screen. Identical to [startRun]; named separately
  /// because that is the button the player sees and the seam we may later want
  /// to instrument differently.
  void retry() {
    final daily = activeDailyChallenge;
    if (daily == null) {
      _startRun(mode: activeMode.value);
    } else {
      _startRun(challenge: daily);
    }
  }

  /// Stops the simulation. No-op outside [GamePhase.playing] so a double tap on
  /// the pause button cannot strand the game.
  void pause() {
    if (phase != GamePhase.playing) {
      return;
    }
    _setPhase(GamePhase.paused);
    audio.pauseBgm();
  }

  void resume() {
    if (phase != GamePhase.paused) {
      return;
    }
    _setPhase(GamePhase.playing);
    audio.resumeBgm();
  }

  /// Abandons any run in progress and returns to the menu.
  void toMenu() {
    world.clearBoard();
    _setPhase(GamePhase.menu);
  }

  void toShop() => _setPhase(GamePhase.shop);

  void toSettings() => _setPhase(GamePhase.settings);

  void toProgression() => _setPhase(GamePhase.progression);

  /// The how-to-play cards. Reachable from the menu and from settings, and
  /// shown automatically on first launch by [finishLoading].
  void toHowTo() => _setPhase(GamePhase.howTo);

  /// Trades a rewarded ad for a second chance at the current altitude.
  ///
  /// Returns false — changing nothing — when the offer is not available, so the
  /// game over overlay can drive its button state off a single call. Capped at
  /// [maxRevivesPerRun] per run.
  Future<bool> revive() async {
    if (activeMode.value == GameMode.oneLife ||
        phase != GamePhase.dead ||
        reviveUsed.value ||
        !ads.isRewardedReady) {
      return false;
    }
    final granted = await ads.showRewarded();
    if (!granted || phase != GamePhase.dead) {
      return false;
    }
    reviveUsed.value = true;
    world.prepareRevive();
    _setPhase(GamePhase.playing);
    audio.resumeBgm();
    return true;
  }

  /// Equips [skin] and persists the choice. Persisted first so [equippedSkin],
  /// which reads straight through to [progress], is already correct when the
  /// world re-reads it.
  Future<void> equipSkin(Skin skin) async {
    await progress.equipSkin(skin.id);
    world.applyEquippedSkin();
  }

  /// Re-applies the music/SFX/haptics toggles after the settings or pause screen
  /// changes them. One call rather than three so no screen can update a subset.
  void applyAudioSettings() {
    audio.applySettings(music: settings.music, sfx: settings.sfx);
    haptics.applySettings(enabled: settings.haptics);
    if (world.isMounted) {
      world.applyAccessibilitySettings();
    }
  }

  // ---------------------------------------------------------------------------
  // Called by the world
  // ---------------------------------------------------------------------------

  /// One obstacle cleared.
  void addScore({bool perfect = false, bool precision = false}) {
    final scoreBeforeClear = score.value;
    obstaclesCleared.value++;
    final comboEnabled = variant.config.perfectComboEnabled;
    if (comboEnabled && perfect) {
      combo.value++;
      perfectPasses.value++;
      if (combo.value > maxCombo.value) {
        maxCombo.value = combo.value;
      }
      multiplier.value = min(5, 1 + combo.value ~/ 3);
      score.value += multiplier.value;
    } else if (variant.config.precisionPassEnabled) {
      score.value++;
      if (precision) {
        precisionPasses.value++;
        precisionChain.value++;
        if (precisionChain.value > maxPrecisionChain.value) {
          maxPrecisionChain.value = precisionChain.value;
        }
        score.value++;
        if (precisionChain.value % precisionBlueprintSize == 0) {
          blueprintsCompleted.value++;
          score.value += precisionBlueprintBonus;
        }
      } else {
        precisionChain.value = 0;
      }
    } else if (variant.config.sugarRushEnabled &&
        sugarRushRemaining.value > 0) {
      score.value += 2;
      sugarRushClears.value++;
      sugarRushRemaining.value--;
    } else if (variant.config.crystalForgeEnabled) {
      score.value++;
      if (perfect) {
        polishedGems.value++;
        crystalChain.value++;
        if (crystalChain.value > maxCrystalChain.value) {
          maxCrystalChain.value = crystalChain.value;
        }
        if (crystalChain.value >= crystalForgeSize) {
          crystalCrownsForged.value++;
          crystalChain.value = 0;
          score.value += crystalForgeBonus;
        }
      } else {
        crystalChain.value = 0;
      }
    } else {
      combo.value = 0;
      multiplier.value = 1;
      score.value++;
    }
    if (activeMode.value == GameMode.precision && !perfect && !precision) {
      score.value = scoreBeforeClear;
    }
    audio.clear();
  }

  /// Zen forgives three mistakes, then ends normally so the practice run can
  /// still bank XP and mission progress.
  bool consumeZenRecovery() {
    if (activeMode.value != GameMode.zen || zenRecoveriesRemaining.value <= 0) {
      return false;
    }
    zenRecoveriesRemaining.value--;
    haptics.light();
    return true;
  }

  /// One star picked up. Banked to [progress] only when the run ends, so a
  /// revive cannot double-credit and a crash mid-run cannot inflate the wallet.
  void addStar({int? identityIndex}) {
    starsThisRun.value += starsPerPickup;
    if (variant.config.harvestBasketEnabled && identityIndex != null) {
      fruitsCollected.value++;
      harvestMask.value |= 1 << (identityIndex % harvestBasketSize);
      if (harvestMask.value == (1 << harvestBasketSize) - 1) {
        basketsCompleted.value++;
        harvestMask.value = 0;
        score.value += harvestBasketBonus;
      }
    }
    if (variant.config.sugarRushEnabled && sugarRushRemaining.value == 0) {
      sugarCharge.value++;
      if (sugarCharge.value >= sugarRushChargeSize) {
        sugarCharge.value = 0;
        sugarRushRemaining.value = sugarRushDuration;
        sugarRushActivations.value++;
      }
    }
    if (variant.config.packShieldEnabled && !packShieldActive.value) {
      packShieldCharge.value++;
      if (packShieldCharge.value >= packShieldChargeSize) {
        packShieldCharge.value = 0;
        packShieldActive.value = true;
        packShieldsEarned.value++;
        world.applyPackShieldState();
      }
    }
    audio.star();
  }

  /// Uses Animal Fun's one-hit protection. Falling never calls this method.
  bool consumePackShield() {
    if (!variant.config.packShieldEnabled || !packShieldActive.value) {
      return false;
    }
    packShieldActive.value = false;
    packRescues.value++;
    score.value += packRescueBonus;
    world.applyPackShieldState();
    audio.clear();
    haptics.light();
    return true;
  }

  /// Rewards Space Fun pilots for waiting until descent before re-igniting.
  void _recordOrbitCadenceJump() {
    if (!variant.config.orbitCadenceEnabled) {
      return;
    }
    if (!_spaceRunLaunched) {
      _spaceRunLaunched = true;
      return;
    }
    if (world.player.velocityY <= 0) {
      orbitCadence.value = 0;
      return;
    }

    gravityAssists.value++;
    orbitCadence.value++;
    if (orbitCadence.value > maxOrbitCadence.value) {
      maxOrbitCadence.value = orbitCadence.value;
    }
    if (orbitCadence.value >= orbitCadenceSize) {
      orbitsCompleted.value++;
      orbitCadence.value = 0;
      score.value += orbitBonus;
    }
  }

  /// Ends the run. Idempotent — the world may detect two causes of death on the
  /// same frame.
  void reportDeath() {
    if (phase != GamePhase.playing) {
      return;
    }
    audio.death();
    haptics.heavy();
    _setPhase(GamePhase.dead);
    _scheduleRunBank();
  }

  void _scheduleRunBank() {
    final capture = _captureRun();
    _bankQueue = _bankQueue.then((_) => _bankCapturedRun(capture));
  }

  _RunCapture _captureRun() {
    final config = variant.config;
    return _RunCapture(
      runId: _runSerial,
      mode: activeMode.value,
      score: score.value,
      obstacles: obstaclesCleared.value,
      collectibles: starsThisRun.value,
      signatureActions: signatureActionsForVariant(
        perfectCombo: config.perfectComboEnabled,
        perfectPasses: perfectPasses.value,
        harvestBasket: config.harvestBasketEnabled,
        baskets: basketsCompleted.value,
        precisionPass: config.precisionPassEnabled,
        precisePasses: precisionPasses.value,
        sugarRush: config.sugarRushEnabled,
        boostedClears: sugarRushClears.value,
        packShield: config.packShieldEnabled,
        rescues: packRescues.value,
        crystalForge: config.crystalForgeEnabled,
        crowns: crystalCrownsForged.value,
        orbitCadence: config.orbitCadenceEnabled,
        orbits: orbitsCompleted.value,
      ),
      now: DateTime.now(),
    );
  }

  Future<void> _bankCapturedRun(_RunCapture capture) async {
    final banked = _bankedRuns[capture.runId] ?? const _BankedRunTotals();
    final scoreProgress = max(0, capture.score - banked.score);
    final obstacleDelta = max(0, capture.obstacles - banked.obstacles);
    final collectibleDelta = max(0, capture.collectibles - banked.collectibles);
    final signatureDelta = max(
      0,
      capture.signatureActions - banked.signatureActions,
    );
    final completedRuns = banked.completedRecorded ? 0 : 1;

    final newBest = await progress.submitScore(capture.score);
    if (newBest) _runsWithNewBest.add(capture.runId);
    if (collectibleDelta > 0) {
      await progress.addStars(collectibleDelta);
    }
    final result = evaluateRunProgress(
      before: progress.progressSnapshot,
      content: progressionContentFor(variant),
      run: RunProgressInput(
        mode: capture.mode,
        score: capture.score,
        scoreProgress: scoreProgress,
        completedRuns: completedRuns,
        baseXp: completedRuns == 0 ? 0 : 20,
        obstacles: obstacleDelta,
        collectibles: collectibleDelta,
        signatureActions: signatureDelta,
        now: capture.now,
      ),
    );
    await progress.recordProgress(result.update);
    _bankedRuns[capture.runId] = _BankedRunTotals(
      score: max(banked.score, capture.score),
      obstacles: max(banked.obstacles, capture.obstacles),
      collectibles: max(banked.collectibles, capture.collectibles),
      signatureActions: max(banked.signatureActions, capture.signatureActions),
      completedRecorded: true,
    );
    final accumulated = _runProgressResults[capture.runId];
    final merged = accumulated == null ? result : accumulated.merging(result);
    _runProgressResults[capture.runId] = merged;

    if (capture.runId == _runSerial && phase == GamePhase.dead) {
      isNewBest.value = _runsWithNewBest.contains(capture.runId);
      lastRunProgress.value = merged;
      progressionRevision.value++;
    } else if (capture.runId != _runSerial) {
      _bankedRuns.remove(capture.runId);
      _runProgressResults.remove(capture.runId);
      _runsWithNewBest.remove(capture.runId);
    }
  }

  // ---------------------------------------------------------------------------
  // App lifecycle
  // ---------------------------------------------------------------------------

  @override
  void lifecycleStateChange(AppLifecycleState state) {
    super.lifecycleStateChange(state);
    switch (state) {
      case AppLifecycleState.resumed:
        // Audio comes back, gameplay does not: resuming the run while the
        // player's thumb is still off the screen is a free death.
        audio.resumeBgm();
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        pause();
        audio.pauseBgm();
      case AppLifecycleState.inactive:
        break;
    }
  }

  // ---------------------------------------------------------------------------
  // Phase / overlay plumbing
  // ---------------------------------------------------------------------------

  /// Overlays mounted in each phase. The HUD stays up behind the pause and game
  /// over panels so the score does not pop out from under them.
  static const Map<GamePhase, List<String>> _overlaysByPhase = {
    GamePhase.loading: [Overlays.loading],
    GamePhase.menu: [Overlays.menu],
    GamePhase.howTo: [Overlays.howTo],
    GamePhase.ready: [Overlays.hud],
    GamePhase.playing: [Overlays.hud],
    GamePhase.paused: [Overlays.hud, Overlays.pause],
    GamePhase.dead: [Overlays.hud, Overlays.gameOver],
    GamePhase.shop: [Overlays.shop],
    GamePhase.settings: [Overlays.settings],
    GamePhase.progression: [Overlays.progression],
    GamePhase.modeSelect: [Overlays.modeSelect],
  };

  void _setPhase(GamePhase next) {
    if (phase == next) {
      return;
    }
    phaseNotifier.value = next;
    _syncOverlays();
  }

  void _syncOverlays() {
    final wanted = _overlaysByPhase[phase]!;
    for (final name in overlays.activeOverlays.toList()) {
      if (!wanted.contains(name)) {
        overlays.remove(name);
      }
    }
    for (final name in wanted) {
      // Guard rather than assert: a headless test, or a screen the UI wave has
      // not registered yet, must not crash the state machine.
      if (overlays.registeredOverlays.contains(name)) {
        overlays.add(name);
      }
    }
  }
}

class _RunCapture {
  const _RunCapture({
    required this.runId,
    required this.mode,
    required this.score,
    required this.obstacles,
    required this.collectibles,
    required this.signatureActions,
    required this.now,
  });

  final int runId;
  final GameMode mode;
  final int score;
  final int obstacles;
  final int collectibles;
  final int signatureActions;
  final DateTime now;
}

class _BankedRunTotals {
  const _BankedRunTotals({
    this.score = 0,
    this.obstacles = 0,
    this.collectibles = 0,
    this.signatureActions = 0,
    this.completedRecorded = false,
  });

  final int score;
  final int obstacles;
  final int collectibles;
  final int signatureActions;
  final bool completedRecorded;
}
