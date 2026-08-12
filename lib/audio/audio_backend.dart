import 'package:flame_audio/flame_audio.dart';

/// The thin platform seam that `FlameAudioController` plays through.
///
/// Everything worth testing about the game's audio — the jump pitch ladder, the
/// death duck, the music/SFX gating, the "asset is missing, stop retrying it"
/// bookkeeping — lives above this line. Nothing below it can run in a unit test,
/// because `audioplayers` needs a real platform channel. Keeping the two apart
/// is what makes `test/audio_controller_test.dart` possible at all.
///
/// Every method here is allowed to throw (missing asset, missing plugin,
/// unsupported platform). Swallowing is the caller's job, not the backend's.
abstract class AudioBackend {
  /// Warms [asset] and reserves [voices] simultaneous voices for it.
  ///
  /// [pitched] cues get an individually rate-controllable voice each; unpitched
  /// cues share a cheaper pooled player. See [FlameAudioBackend.loadSfx].
  Future<void> loadSfx(
    String asset, {
    required int voices,
    required bool pitched,
  });

  /// Fires one voice of [asset]. [rate] is a playback-rate multiplier, so 1.0 is
  /// the recorded pitch and 1.5 is a perfect fifth up-ish.
  Future<void> playSfx(
    String asset, {
    required double volume,
    required double rate,
  });

  /// Warms the music asset without playing it — on web, playback may only start
  /// from a user gesture.
  Future<void> loadMusic(String asset);

  Future<void> playMusic(String asset, {required double volume});
  Future<void> stopMusic();
  Future<void> pauseMusic();
  Future<void> resumeMusic();

  /// Used for the death duck, which is a volume ramp rather than a stop so the
  /// loop keeps its playhead across a run boundary.
  Future<void> setMusicVolume(double volume);

  Future<void> dispose();
}

/// [AudioBackend] on top of `flame_audio` / `audioplayers`.
class FlameAudioBackend implements AudioBackend {
  final Map<String, AudioPool> _pools = {};
  final Map<String, _VoiceRing> _rings = {};
  AudioPlayer? _musicPlayer;

  /// Mirrors what `FlameAudio` uses internally: never steal audio focus, since a
  /// casual game has no business interrupting the player's podcast.
  static final AudioContext _context =
      AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build();

  @override
  Future<void> loadSfx(
    String asset, {
    required int voices,
    required bool pitched,
  }) async {
    // Throws when the file is absent, which is exactly how the controller learns
    // to skip this cue for the rest of the session.
    await FlameAudio.audioCache.load(asset);
    if (pitched) {
      // `AudioPool` hands back only a stop callback, never the player, so there
      // is no way to set a per-voice playback rate through it. Pitched cues get
      // a hand-rolled ring of the same size instead.
      _rings[asset] = await _VoiceRing.create(asset, voices, _context);
    } else {
      _pools[asset] = await FlameAudio.createPool(asset, maxPlayers: voices);
    }
  }

  @override
  Future<void> playSfx(
    String asset, {
    required double volume,
    required double rate,
  }) async {
    final ring = _rings[asset];
    if (ring != null) {
      return ring.play(volume: volume, rate: rate);
    }
    final pool = _pools[asset];
    if (pool != null) {
      await pool.start(volume: volume);
      return;
    }
    // Never preloaded (preload skipped or still running) — take the slow path
    // rather than dropping the cue.
    await FlameAudio.play(asset, volume: volume);
  }

  @override
  Future<void> loadMusic(String asset) => FlameAudio.audioCache.load(asset);

  @override
  Future<void> playMusic(String asset, {required double volume}) async {
    final player = await _music();
    await player.setReleaseMode(ReleaseMode.loop);
    await player.setVolume(volume);
    await player.setSource(AssetSource(asset));
    await player.resume();
  }

  @override
  Future<void> stopMusic() async => _musicPlayer?.stop();

  @override
  Future<void> pauseMusic() async => _musicPlayer?.pause();

  @override
  Future<void> resumeMusic() async => _musicPlayer?.resume();

  @override
  Future<void> setMusicVolume(double volume) async =>
      _musicPlayer?.setVolume(volume);

  @override
  Future<void> dispose() async {
    await Future.wait([
      ..._pools.values.map((pool) => pool.dispose()),
      ..._rings.values.map((ring) => ring.dispose()),
      if (_musicPlayer != null) _musicPlayer!.dispose(),
    ]);
    _pools.clear();
    _rings.clear();
    _musicPlayer = null;
  }

  Future<AudioPlayer> _music() async {
    final existing = _musicPlayer;
    if (existing != null) {
      return existing;
    }
    final player = AudioPlayer()..audioCache = FlameAudio.audioCache;
    await player.setAudioContext(_context);
    _musicPlayer = player;
    return player;
  }
}

/// A fixed ring of pre-sourced players, cycled round-robin.
///
/// Round-robin rather than "first free" on purpose: a tap only ever cuts off the
/// voice from `size` taps ago, which at six voices is inaudible, and the player
/// count is bounded so rapid tapping cannot leak players.
class _VoiceRing {
  _VoiceRing(this._players);

  final List<AudioPlayer> _players;
  int _next = 0;

  static Future<_VoiceRing> create(
    String asset,
    int size,
    AudioContext context,
  ) async {
    final players = <AudioPlayer>[];
    for (var i = 0; i < size; i++) {
      final player = AudioPlayer()..audioCache = FlameAudio.audioCache;
      await player.setAudioContext(context);
      await player.setPlayerMode(PlayerMode.lowLatency);
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setSource(AssetSource(asset));
      players.add(player);
    }
    return _VoiceRing(players);
  }

  Future<void> play({required double volume, required double rate}) async {
    final player = _players[_next];
    _next = (_next + 1) % _players.length;
    await player.stop();
    await player.setVolume(volume);
    await player.setPlaybackRate(rate);
    await player.resume();
  }

  Future<void> dispose() async {
    await Future.wait(_players.map((player) => player.dispose()));
    _players.clear();
  }
}
