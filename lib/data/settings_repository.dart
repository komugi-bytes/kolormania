/// User preferences. Same synchronous-read / async-write shape as
/// [ProgressRepository].
abstract class SettingsRepository {
  Future<void> load();

  bool get music;
  Future<void> setMusic(bool value);

  bool get sfx;
  Future<void> setSfx(bool value);

  bool get haptics;
  Future<void> setHaptics(bool value);

  /// Adds shape symbols to Color Fun identities for colour-vision access.
  bool get colorSymbols;
  Future<void> setColorSymbols(bool value);

  /// Drives whether the how-to-play cards are shown automatically on launch.
  bool get hasSeenTutorial;
  Future<void> markTutorialSeen();
}
