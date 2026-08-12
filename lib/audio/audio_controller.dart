import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'audio_backend.dart';

/// Every sound the game makes goes through this interface.
///
/// Implementations must never throw when an asset is missing — a missing file
/// degrades to silence, never to a crash. See docs/GAME_DESIGN.md §10.
abstract class AudioController {
  /// Called once on the loading screen. Must fully warm the cache so the first
  /// jump does not stutter.
  Future<void> preload();

  /// Pitch steps up on consecutive jumps and resets on death.
  void jump();
  void switchColor();
  void star();
  void clear();
  void death();

  Future<void> startBgm();
  Future<void> stopBgm();
  void pauseBgm();
  void resumeBgm();

  /// Re-read the user's music/SFX toggles from settings.
  void applySettings({required bool music, required bool sfx});
}

/// Safe no-op implementation. Used in tests, and as the fallback until the
/// audio assets land so that nothing else is ever blocked on them.
class NullAudioController implements AudioController {
  const NullAudioController();

  @override
  Future<void> preload() async {}

  @override
  void jump() {}

  @override
  void switchColor() {}

  @override
  void star() {}

  @override
  void clear() {}

  @override
  void death() {}

  @override
  Future<void> startBgm() async {}

  @override
  Future<void> stopBgm() async {}

  @override
  void pauseBgm() {}

  @override
  void resumeBgm() {}

  @override
  void applySettings({required bool music, required bool sfx}) {}
}

/// The real implementation, on `flame_audio` via [AudioBackend].
///
/// The audio files are the one asset the repo cannot generate (§10), so they may
/// simply not be there. That is the governing constraint of this class: a
/// missing file, a missing plugin, or a platform that cannot play at all must
/// degrade to silence. Every backend call is therefore wrapped so that the first
/// failure for a cue is reported once and the cue is then skipped permanently,
/// rather than throwing on the game loop or logging on every single tap.
///
/// **The shell must call these** — this class deliberately registers no
/// `WidgetsBindingObserver` of its own, because the game owns lifecycle:
///
/// * [preload] once, from the loading screen.
/// * [startRun] at the start of every run, to reset the jump pitch ladder and
///   undo the death duck.
/// * [pauseBgm] when the app backgrounds, [resumeBgm] when it foregrounds.
/// * [applySettings] whenever the music/SFX toggles change.
///
/// **Web:** the first playback must follow a user gesture, so [preload] warms
/// the music asset but never starts it. [startBgm] has to be called from a tap
/// handler — the menu's tap-to-play already provides one.
class FlameAudioController implements AudioController {
  /// [backend] is injectable so the pitch ladder, ducking and gating logic can
  /// be tested without an audio device.
  FlameAudioController({AudioBackend? backend, String? assetDirectory})
    : _backend = backend ?? FlameAudioBackend(),
      _assetDirectory = assetDirectory;

  static const String jumpAsset = 'jump.wav';
  static const String switchAsset = 'switch.wav';
  static const String starAsset = 'star.wav';
  static const String clearAsset = 'clear.wav';
  static const String deathAsset = 'death.wav';
  static const String bgmAsset = 'bgm.mp3';

  /// Mixed against each other, not against a master fader — the game runs no
  /// compressor, so these are the final levels. Music sits far under the SFX
  /// because it plays for whole sessions (§10).
  static const double jumpVolume = 0.55;
  static const double switchVolume = 0.80;
  static const double starVolume = 0.45;
  static const double clearVolume = 0.35;
  static const double deathVolume = 0.90;
  static const double bgmVolume = 0.28;

  /// Consecutive jumps over which the pitch climbs before it holds. Past this it
  /// stops rising: an uncapped ladder turns shrill inside one good run.
  static const int jumpPitchSteps = 8;

  /// Playback rate at the top of the ladder. 1.5 is about a fifth up.
  static const double jumpPitchTop = 1.5;

  /// Enough voices that a fast tapper never hears a cue cut itself off, few
  /// enough that the pool stays bounded.
  static const int jumpVoices = 6;
  static const int _sfxVoices = 3;

  /// The duck is a ramp rather than a stop so the loop keeps its playhead and
  /// comes back mid-phrase on the next run (§10).
  static const Duration duckDuration = Duration(milliseconds: 200);
  static const Duration _rampTick = Duration(milliseconds: 20);

  final AudioBackend _backend;
  final String? _assetDirectory;

  String _asset(String name) =>
      _assetDirectory == null ? name : '$_assetDirectory/$name';
  String get _jumpAsset => _asset(jumpAsset);
  String get _switchAsset => _asset(switchAsset);
  String get _starAsset => _asset(starAsset);
  String get _clearAsset => _asset(clearAsset);
  String get _deathAsset => _asset(deathAsset);
  String get _bgmAsset => _asset(bgmAsset);

  /// Assets that have failed at least once. Checked before every play so a
  /// missing file costs one failure per session, not one per tap.
  final Set<String> _unavailable = {};

  /// Keys already reported, so a broken asset cannot spam the log.
  final Set<String> _reported = {};

  bool _music = true;
  bool _sfx = true;
  bool _preloadStarted = false;

  /// The game has asked for music; distinct from [_bgmPlaying] so that toggling
  /// music off and back on can restore what the game wanted.
  bool _bgmWanted = false;
  bool _bgmPlaying = false;
  bool _bgmPaused = false;

  double _bgmLevel = bgmVolume;
  Timer? _ramp;

  int _jumpStep = 0;

  @override
  Future<void> preload() async {
    if (_preloadStarted) {
      return;
    }
    _preloadStarted = true;
    await Future.wait([
      _load(_jumpAsset, voices: jumpVoices, pitched: true),
      _load(_switchAsset, voices: _sfxVoices, pitched: false),
      _load(_starAsset, voices: _sfxVoices, pitched: false),
      _load(_clearAsset, voices: _sfxVoices, pitched: false),
      _load(_deathAsset, voices: _sfxVoices, pitched: false),
      // Warmed but not started: web needs a gesture before the first playback.
      _guard(_bgmAsset, 'load', () => _backend.loadMusic(_bgmAsset)),
    ]);
  }

  @override
  void jump() {
    // The ladder tracks the run, not the audio, so it advances even while the
    // SFX toggle is off — flipping the toggle mid-run must not rewind the pitch.
    final rate = jumpPlaybackRate;
    _jumpStep++;
    _play(_jumpAsset, jumpVolume, rate: rate);
  }

  @override
  void switchColor() => _play(_switchAsset, switchVolume);

  @override
  void star() => _play(_starAsset, starVolume);

  @override
  void clear() => _play(_clearAsset, clearVolume);

  @override
  void death() {
    _jumpStep = 0;
    _play(_deathAsset, deathVolume);
    _rampBgmTo(0);
  }

  /// Resets the jump pitch ladder and lifts the death duck. Call at the start of
  /// every run; there is no other hook that can tell a retry from a death.
  void startRun() {
    _jumpStep = 0;
    _rampBgmTo(bgmVolume);
  }

  /// The rate the *next* [jump] will use.
  @visibleForTesting
  double get jumpPlaybackRate {
    final progress = math.min(_jumpStep, jumpPitchSteps) / jumpPitchSteps;
    return 1.0 + (jumpPitchTop - 1.0) * progress;
  }

  @override
  Future<void> startBgm() async {
    _bgmWanted = true;
    if (!_music || _bgmPlaying || _unavailable.contains(_bgmAsset)) {
      return;
    }
    // Set before the await so a second synchronous call cannot stack a loop.
    _bgmPlaying = true;
    _bgmPaused = false;
    _ramp?.cancel();
    _ramp = null;
    _bgmLevel = bgmVolume;
    await _guard(
      _bgmAsset,
      'play',
      () => _backend.playMusic(_bgmAsset, volume: bgmVolume),
    );
    if (_unavailable.contains(_bgmAsset)) {
      // The loop never started; do not leave the flag claiming it did.
      _bgmPlaying = false;
    }
  }

  @override
  Future<void> stopBgm() async {
    _bgmWanted = false;
    await _stopBgmTrack();
  }

  @override
  void pauseBgm() {
    if (!_bgmPlaying || _bgmPaused) {
      return;
    }
    _bgmPaused = true;
    unawaited(_guard(_bgmAsset, 'pause', _backend.pauseMusic));
  }

  @override
  void resumeBgm() {
    if (!_bgmPlaying || !_bgmPaused) {
      return;
    }
    _bgmPaused = false;
    unawaited(_guard(_bgmAsset, 'resume', _backend.resumeMusic));
  }

  @override
  void applySettings({required bool music, required bool sfx}) {
    _sfx = sfx;
    if (music == _music) {
      return;
    }
    _music = music;
    if (!music) {
      unawaited(_stopBgmTrack());
    } else if (_bgmWanted) {
      unawaited(startBgm());
    }
  }

  /// Releases every player. The game shell owns the controller's lifetime; this
  /// exists for tests and for hot-restart hygiene.
  Future<void> dispose() async {
    _ramp?.cancel();
    _ramp = null;
    await _guard('backend', 'dispose', _backend.dispose);
  }

  Future<void> _stopBgmTrack() async {
    _ramp?.cancel();
    _ramp = null;
    if (!_bgmPlaying) {
      return;
    }
    _bgmPlaying = false;
    _bgmPaused = false;
    await _guard(_bgmAsset, 'stop', _backend.stopMusic);
  }

  Future<void> _load(
    String asset, {
    required int voices,
    required bool pitched,
  }) {
    return _guard(
      asset,
      'load',
      () => _backend.loadSfx(asset, voices: voices, pitched: pitched),
    );
  }

  void _play(String asset, double volume, {double rate = 1.0}) {
    if (!_sfx || _unavailable.contains(asset)) {
      return;
    }
    // Fire and forget: a tap must never wait on a platform channel.
    unawaited(
      _guard(
        asset,
        'play',
        () => _backend.playSfx(asset, volume: volume, rate: rate),
      ),
    );
  }

  /// Steps [_bgmLevel] to [target] over [duckDuration].
  void _rampBgmTo(double target) {
    _ramp?.cancel();
    _ramp = null;
    if (!_bgmPlaying) {
      // Nothing to ramp, but remember the level so a later start is not silent.
      _bgmLevel = target;
      return;
    }
    final from = _bgmLevel;
    if (from == target) {
      return;
    }
    final steps = duckDuration.inMilliseconds ~/ _rampTick.inMilliseconds;
    var tick = 0;
    _ramp = Timer.periodic(_rampTick, (timer) {
      tick++;
      _bgmLevel =
          tick >= steps ? target : from + (target - from) * tick / steps;
      if (tick >= steps) {
        timer.cancel();
        _ramp = null;
      }
      unawaited(
        _guard(_bgmAsset, 'volume', () => _backend.setMusicVolume(_bgmLevel)),
      );
    });
  }

  /// Runs [body], swallowing anything it throws.
  ///
  /// A failure marks [asset] unavailable for the rest of the session, so the
  /// next tap skips it outright instead of paying for another failed platform
  /// round trip, and reports it exactly once.
  Future<void> _guard(
    String asset,
    String op,
    Future<void> Function() body,
  ) async {
    if (_unavailable.contains(asset)) {
      return;
    }
    try {
      await body();
    } catch (error) {
      _unavailable.add(asset);
      if (_reported.add('$asset:$op')) {
        debugPrint(
          'Colorfun audio: $op failed for "$asset" — '
          'muting this cue for the session ($error)',
        );
      }
    }
  }
}
