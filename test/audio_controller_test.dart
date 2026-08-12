import 'package:colorfun/audio/audio_backend.dart';
import 'package:colorfun/audio/audio_controller.dart';
import 'package:colorfun/audio/recording_audio_controller.dart';
import 'package:flutter_test/flutter_test.dart';

/// One attempted playback, so tests can assert on volume and pitch.
class _Shot {
  const _Shot(this.asset, this.volume, this.rate);

  final String asset;
  final double volume;
  final double rate;
}

/// A backend that succeeds silently and records everything, except for assets
/// listed in [missing], which throw the way a truly absent file does.
class _FakeBackend implements AudioBackend {
  _FakeBackend({this.missing = const <String>{}});

  final Set<String> missing;

  final List<String> loaded = <String>[];
  final List<_Shot> shots = <_Shot>[];
  final List<String> musicOps = <String>[];
  final List<double> musicVolumes = <double>[];

  List<_Shot> shotsOf(String asset) =>
      shots.where((s) => s.asset == asset).toList();

  void _check(String asset) {
    if (missing.contains(asset)) {
      throw StateError('Unable to load asset: "assets/audio/$asset"');
    }
  }

  @override
  Future<void> loadSfx(
    String asset, {
    required int voices,
    required bool pitched,
  }) async {
    _check(asset);
    loaded.add(asset);
  }

  @override
  Future<void> playSfx(
    String asset, {
    required double volume,
    required double rate,
  }) async {
    _check(asset);
    shots.add(_Shot(asset, volume, rate));
  }

  @override
  Future<void> loadMusic(String asset) async {
    _check(asset);
    loaded.add(asset);
  }

  @override
  Future<void> playMusic(String asset, {required double volume}) async {
    _check(asset);
    musicOps.add('play');
    musicVolumes.add(volume);
  }

  @override
  Future<void> stopMusic() async => musicOps.add('stop');

  @override
  Future<void> pauseMusic() async => musicOps.add('pause');

  @override
  Future<void> resumeMusic() async => musicOps.add('resume');

  @override
  Future<void> setMusicVolume(double volume) async => musicVolumes.add(volume);

  @override
  Future<void> dispose() async => musicOps.add('dispose');
}

/// Waits for the fire-and-forget microtasks the void cue methods spawn.
Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('jump pitch ladder', () {
    test('steps up on consecutive jumps and holds at the cap', () async {
      final backend = _FakeBackend();
      final audio = FlameAudioController(backend: backend);
      await audio.preload();

      for (var i = 0; i < FlameAudioController.jumpPitchSteps + 4; i++) {
        audio.jump();
      }
      await settle();

      final rates =
          backend
              .shotsOf(FlameAudioController.jumpAsset)
              .map((s) => s.rate)
              .toList();

      expect(rates.first, 1.0);
      expect(
        rates[FlameAudioController.jumpPitchSteps],
        closeTo(FlameAudioController.jumpPitchTop, 1e-9),
      );
      // Strictly rising up to the cap, then flat.
      for (var i = 1; i <= FlameAudioController.jumpPitchSteps; i++) {
        expect(rates[i], greaterThan(rates[i - 1]));
      }
      for (var i = FlameAudioController.jumpPitchSteps; i < rates.length; i++) {
        expect(rates[i], closeTo(FlameAudioController.jumpPitchTop, 1e-9));
      }
    });

    test('never exceeds the cap however long the run gets', () async {
      final backend = _FakeBackend();
      final audio = FlameAudioController(backend: backend);
      await audio.preload();

      for (var i = 0; i < 500; i++) {
        audio.jump();
      }
      await settle();

      expect(
        backend
            .shotsOf(FlameAudioController.jumpAsset)
            .every((s) => s.rate <= FlameAudioController.jumpPitchTop),
        isTrue,
      );
    });

    test('resets on death', () async {
      final backend = _FakeBackend();
      final audio = FlameAudioController(backend: backend);
      await audio.preload();

      for (var i = 0; i < 5; i++) {
        audio.jump();
      }
      audio.death();
      audio.jump();
      await settle();

      expect(backend.shotsOf(FlameAudioController.jumpAsset).last.rate, 1.0);
    });

    test('resets on a new run', () async {
      final backend = _FakeBackend();
      final audio = FlameAudioController(backend: backend);
      await audio.preload();

      for (var i = 0; i < 5; i++) {
        audio.jump();
      }
      expect(audio.jumpPlaybackRate, greaterThan(1.0));

      audio.startRun();
      expect(audio.jumpPlaybackRate, 1.0);
    });

    test(
      'advances even while SFX are off, so toggling does not rewind it',
      () async {
        final backend = _FakeBackend();
        final audio = FlameAudioController(backend: backend);
        await audio.preload();

        audio.applySettings(music: true, sfx: false);
        for (var i = 0; i < 4; i++) {
          audio.jump();
        }
        audio.applySettings(music: true, sfx: true);
        audio.jump();
        await settle();

        final shots = backend.shotsOf(FlameAudioController.jumpAsset);
        expect(shots, hasLength(1));
        expect(shots.single.rate, greaterThan(1.0));
      },
    );
  });

  group('preload', () {
    test('flavor directory scopes every audio asset', () async {
      final backend = _FakeBackend();
      final audio = FlameAudioController(
        backend: backend,
        assetDirectory: 'spacefun',
      );
      await audio.preload();

      expect(backend.loaded, hasLength(6));
      expect(backend.loaded, everyElement(startsWith('spacefun/')));
    });

    test('warms every SFX but never autoplays the music', () async {
      final backend = _FakeBackend();
      final audio = FlameAudioController(backend: backend);
      await audio.preload();

      expect(
        backend.loaded,
        containsAll(<String>[
          FlameAudioController.jumpAsset,
          FlameAudioController.switchAsset,
          FlameAudioController.starAsset,
          FlameAudioController.clearAsset,
          FlameAudioController.deathAsset,
          FlameAudioController.bgmAsset,
        ]),
      );
      // Web requires a user gesture before the first playback.
      expect(backend.musicOps, isEmpty);
    });

    test('is idempotent', () async {
      final backend = _FakeBackend();
      final audio = FlameAudioController(backend: backend);
      await audio.preload();
      await audio.preload();

      expect(backend.loaded, hasLength(6));
    });
  });

  group('missing assets', () {
    test('no cue throws when every file is absent', () async {
      final backend = _FakeBackend(
        missing: <String>{
          FlameAudioController.jumpAsset,
          FlameAudioController.switchAsset,
          FlameAudioController.starAsset,
          FlameAudioController.clearAsset,
          FlameAudioController.deathAsset,
          FlameAudioController.bgmAsset,
        },
      );
      final audio = FlameAudioController(backend: backend);

      await audio.preload();
      audio
        ..jump()
        ..switchColor()
        ..star()
        ..clear()
        ..death()
        ..pauseBgm()
        ..resumeBgm();
      await audio.startBgm();
      await audio.stopBgm();
      await settle();

      expect(backend.shots, isEmpty);
      expect(backend.musicOps, isEmpty);
    });

    test('a failed cue is skipped, not retried on every tap', () async {
      final backend = _FakeBackend(
        missing: <String>{FlameAudioController.starAsset},
      );
      final audio = FlameAudioController(backend: backend);
      // No preload: the very first star() is what discovers the failure.
      for (var i = 0; i < 20; i++) {
        audio.star();
        await settle();
      }

      expect(backend.shotsOf(FlameAudioController.starAsset), isEmpty);
      expect(backend.loaded, isEmpty);
    });

    test('one missing file does not silence the others', () async {
      final backend = _FakeBackend(
        missing: <String>{FlameAudioController.jumpAsset},
      );
      final audio = FlameAudioController(backend: backend);
      await audio.preload();

      audio
        ..jump()
        ..star();
      await audio.startBgm();
      await settle();

      expect(backend.shotsOf(FlameAudioController.jumpAsset), isEmpty);
      expect(backend.shotsOf(FlameAudioController.starAsset), hasLength(1));
      expect(backend.musicOps, contains('play'));
    });
  });

  group('bgm', () {
    test('startBgm is idempotent and does not stack loops', () async {
      final backend = _FakeBackend();
      final audio = FlameAudioController(backend: backend);
      await audio.preload();

      await audio.startBgm();
      await audio.startBgm();
      await audio.startBgm();

      expect(backend.musicOps.where((op) => op == 'play'), hasLength(1));
    });

    test('concurrent startBgm calls still only start one loop', () async {
      final backend = _FakeBackend();
      final audio = FlameAudioController(backend: backend);
      await audio.preload();

      await Future.wait(<Future<void>>[
        audio.startBgm(),
        audio.startBgm(),
        audio.startBgm(),
      ]);

      expect(backend.musicOps.where((op) => op == 'play'), hasLength(1));
    });

    test('restarts after a stop', () async {
      final backend = _FakeBackend();
      final audio = FlameAudioController(backend: backend);
      await audio.preload();

      await audio.startBgm();
      await audio.stopBgm();
      await audio.startBgm();

      expect(backend.musicOps, <String>['play', 'stop', 'play']);
    });

    test(
      'pause and resume are idempotent and inert when not playing',
      () async {
        final backend = _FakeBackend();
        final audio = FlameAudioController(backend: backend);
        await audio.preload();

        audio
          ..pauseBgm()
          ..resumeBgm();
        await settle();
        expect(backend.musicOps, isEmpty);

        await audio.startBgm();
        audio
          ..pauseBgm()
          ..pauseBgm()
          ..resumeBgm()
          ..resumeBgm();
        await settle();

        expect(backend.musicOps, <String>['play', 'pause', 'resume']);
      },
    );
  });

  group('applySettings', () {
    test('gates SFX immediately', () async {
      final backend = _FakeBackend();
      final audio = FlameAudioController(backend: backend);
      await audio.preload();

      audio.applySettings(music: true, sfx: false);
      audio
        ..star()
        ..clear()
        ..switchColor();
      await settle();
      expect(backend.shots, isEmpty);

      audio.applySettings(music: true, sfx: true);
      audio.star();
      await settle();
      expect(backend.shots, hasLength(1));
    });

    test(
      'stops the music mid-playback and restarts it when re-enabled',
      () async {
        final backend = _FakeBackend();
        final audio = FlameAudioController(backend: backend);
        await audio.preload();
        await audio.startBgm();

        audio.applySettings(music: false, sfx: true);
        await settle();
        expect(backend.musicOps, <String>['play', 'stop']);

        audio.applySettings(music: true, sfx: true);
        await settle();
        expect(backend.musicOps, <String>['play', 'stop', 'play']);
      },
    );

    test('does not start music the game never asked for', () async {
      final backend = _FakeBackend();
      final audio = FlameAudioController(backend: backend);
      await audio.preload();

      audio.applySettings(music: false, sfx: true);
      audio.applySettings(music: true, sfx: true);
      await settle();

      expect(backend.musicOps, isEmpty);
    });

    test(
      'startBgm while music is off stays silent until it is re-enabled',
      () async {
        final backend = _FakeBackend();
        final audio = FlameAudioController(backend: backend);
        await audio.preload();

        audio.applySettings(music: false, sfx: true);
        await audio.startBgm();
        expect(backend.musicOps, isEmpty);

        audio.applySettings(music: true, sfx: true);
        await settle();
        expect(backend.musicOps, <String>['play']);
      },
    );
  });

  group('death duck', () {
    test(
      'ramps the music down to silence and back up on the next run',
      () async {
        final backend = _FakeBackend();
        final audio = FlameAudioController(backend: backend);
        await audio.preload();
        await audio.startBgm();

        audio.death();
        await Future<void>.delayed(
          FlameAudioController.duckDuration + const Duration(milliseconds: 80),
        );

        // First entry is the startBgm level; the rest is the ramp.
        final duck = backend.musicVolumes.sublist(1);
        expect(duck.length, greaterThan(1), reason: 'a ramp, not a single set');
        expect(duck.first, lessThan(FlameAudioController.bgmVolume));
        expect(duck.last, 0.0);
        // The loop keeps playing; ducking must not stop it.
        expect(backend.musicOps, <String>['play']);

        backend.musicVolumes.clear();
        audio.startRun();
        await Future<void>.delayed(
          FlameAudioController.duckDuration + const Duration(milliseconds: 80),
        );

        expect(backend.musicVolumes.last, FlameAudioController.bgmVolume);
      },
    );
  });

  group('RecordingAudioController', () {
    test('counts cues so callers can assert "death fired exactly once"', () {
      final audio =
          RecordingAudioController()
            ..jump()
            ..jump()
            ..death();

      expect(audio.countOf(RecordingAudioController.cueDeath), 1);
      expect(audio.countOf(RecordingAudioController.cueJump), 2);
      expect(audio.cues, <String>['jump', 'jump', 'death']);
    });

    test('tracks the last applied settings', () {
      final audio =
          RecordingAudioController()..applySettings(music: false, sfx: true);

      expect(audio.music, isFalse);
      expect(audio.sfx, isTrue);
    });
  });

  test('NullAudioController stays silent without throwing', () async {
    const audio = NullAudioController();
    await audio.preload();
    audio
      ..jump()
      ..switchColor()
      ..star()
      ..clear()
      ..death()
      ..pauseBgm()
      ..resumeBgm()
      ..applySettings(music: false, sfx: false);
    await audio.startBgm();
    await audio.stopBgm();
  });
}
