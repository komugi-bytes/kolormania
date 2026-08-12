import 'audio_controller.dart';

/// An [AudioController] that records cue names instead of making sound.
///
/// Lives in `lib/` rather than `test/` so that any layer — game, world,
/// overlays — can be handed one and asserted against ("the death cue fired
/// exactly once") without a real audio device or a dependency on another
/// package's test folder.
class RecordingAudioController implements AudioController {
  /// Cue names in call order. See the `cue*` constants for the exact strings.
  final List<String> cues = <String>[];

  static const String cuePreload = 'preload';
  static const String cueJump = 'jump';
  static const String cueSwitch = 'switch';
  static const String cueStar = 'star';
  static const String cueClear = 'clear';
  static const String cueDeath = 'death';
  static const String cueStartBgm = 'startBgm';
  static const String cueStopBgm = 'stopBgm';
  static const String cuePauseBgm = 'pauseBgm';
  static const String cueResumeBgm = 'resumeBgm';
  static const String cueStartRun = 'startRun';
  static const String cueApplySettings = 'applySettings';

  /// Last values seen by [applySettings]; they start at the shipped defaults.
  bool music = true;
  bool sfx = true;

  /// Number of times [cue] was recorded — the usual assertion is `== 1`.
  int countOf(String cue) => cues.where((c) => c == cue).length;

  /// Forgets every recorded cue, for tests that assert per-phase.
  void reset() => cues.clear();

  @override
  Future<void> preload() async => cues.add(cuePreload);

  @override
  void jump() => cues.add(cueJump);

  @override
  void switchColor() => cues.add(cueSwitch);

  @override
  void star() => cues.add(cueStar);

  @override
  void clear() => cues.add(cueClear);

  @override
  void death() => cues.add(cueDeath);

  /// Mirrors [FlameAudioController.startRun] so a game object typed against the
  /// concrete controller can be exercised against this double too.
  void startRun() => cues.add(cueStartRun);

  @override
  Future<void> startBgm() async => cues.add(cueStartBgm);

  @override
  Future<void> stopBgm() async => cues.add(cueStopBgm);

  @override
  void pauseBgm() => cues.add(cuePauseBgm);

  @override
  void resumeBgm() => cues.add(cueResumeBgm);

  @override
  void applySettings({required bool music, required bool sfx}) {
    this.music = music;
    this.sfx = sfx;
    cues.add(cueApplySettings);
  }
}
