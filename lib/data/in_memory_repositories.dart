import 'progress_repository.dart';
import 'settings_repository.dart';
import 'skins.dart';

/// [ProgressRepository] with no storage behind it.
///
/// This is what every other layer's tests and the widget previews run against,
/// so it is held to the same behavioural contract as the disk-backed
/// implementation — the shared suite in `test/data/` runs against both. Seed
/// values exist so a preview can show a populated shop without a fake write
/// sequence.
class InMemoryProgressRepository implements EngagementProgressRepository {
  InMemoryProgressRepository({
    int bestScore = 0,
    int stars = 0,
    Set<String> ownedSkins = const <String>{},
    String? equippedSkin,
    ProgressSnapshot? progressSnapshot,
  }) : _bestScore = bestScore < 0 ? 0 : bestScore,
       _stars = stars < 0 ? 0 : stars,
       _progressSnapshot = progressSnapshot ?? ProgressSnapshot.initial,
       _ownedSkins = <String>{...ownedSkins, defaultSkin.id} {
    _equippedSkin =
        equippedSkin != null && _ownedSkins.contains(equippedSkin)
            ? equippedSkin
            : defaultSkin.id;
  }

  int _bestScore;
  int _stars;
  final Set<String> _ownedSkins;
  late String _equippedSkin;
  ProgressSnapshot _progressSnapshot;

  /// Nothing to warm; kept so callers can treat both implementations alike.
  @override
  Future<void> load() async {}

  @override
  int get bestScore => _bestScore;

  @override
  Future<bool> submitScore(int score) async {
    if (score <= _bestScore) return false;
    _bestScore = score;
    return true;
  }

  @override
  int get stars => _stars;

  @override
  Future<void> addStars(int amount) async {
    if (amount <= 0) return;
    _stars += amount;
  }

  @override
  Future<bool> spendStars(int amount) async {
    if (amount < 0) return false;
    if (amount > _stars) return false;
    _stars -= amount;
    return true;
  }

  @override
  Set<String> get ownedSkins => Set<String>.unmodifiable(_ownedSkins);

  @override
  Future<void> unlockSkin(String id) async {
    _ownedSkins.add(id);
  }

  @override
  String get equippedSkin => _equippedSkin;

  @override
  Future<void> equipSkin(String id) async {
    _equippedSkin = id;
  }

  @override
  ProgressSnapshot get progressSnapshot => _progressSnapshot;

  @override
  Future<ProgressSnapshot> recordProgress(ProgressUpdate update) async {
    _progressSnapshot = _progressSnapshot.applying(update);
    return _progressSnapshot;
  }

  /// Progress only, matching the disk-backed repository: settings live in a
  /// separate repository and are not touched here.
  @override
  Future<void> resetAll() async {
    _bestScore = 0;
    _stars = 0;
    _ownedSkins
      ..clear()
      ..add(defaultSkin.id);
    _equippedSkin = defaultSkin.id;
    _progressSnapshot = ProgressSnapshot.initial;
  }
}

/// [SettingsRepository] with no storage behind it. Defaults match the
/// disk-backed implementation's first-launch state.
class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository({
    bool music = true,
    bool sfx = true,
    bool haptics = true,
    bool colorSymbols = false,
    bool hasSeenTutorial = false,
  }) : _music = music,
       _sfx = sfx,
       _haptics = haptics,
       _colorSymbols = colorSymbols,
       _seenTutorial = hasSeenTutorial;

  bool _music;
  bool _sfx;
  bool _haptics;
  bool _colorSymbols;
  bool _seenTutorial;

  @override
  Future<void> load() async {}

  @override
  bool get music => _music;

  @override
  Future<void> setMusic(bool value) async {
    _music = value;
  }

  @override
  bool get sfx => _sfx;

  @override
  Future<void> setSfx(bool value) async {
    _sfx = value;
  }

  @override
  bool get haptics => _haptics;

  @override
  Future<void> setHaptics(bool value) async {
    _haptics = value;
  }

  @override
  bool get colorSymbols => _colorSymbols;

  @override
  Future<void> setColorSymbols(bool value) async {
    _colorSymbols = value;
  }

  @override
  bool get hasSeenTutorial => _seenTutorial;

  @override
  Future<void> markTutorialSeen() async {
    _seenTutorial = true;
  }
}
