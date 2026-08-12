import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'progress_repository.dart';
import 'settings_repository.dart';
import 'skins.dart';

/// Every key this app writes, in one block so the storage surface is auditable
/// and collisions with other plugins are impossible. All keys are namespaced;
/// none of them may ever be renamed without a migration, because a rename
/// silently resets the player.
abstract final class _Keys {
  static const String bestScore = 'colorfun.bestScore';
  static const String stars = 'colorfun.stars';
  static const String ownedSkins = 'colorfun.ownedSkins';
  static const String equippedSkin = 'colorfun.equippedSkin';
  static const String progressionSnapshot = 'colorfun.progression.snapshot';

  /// Cleared by [SharedPreferencesProgressRepository.resetAll]. Settings keys
  /// are deliberately absent — see the doc on that method.
  static const List<String> progress = <String>[
    bestScore,
    stars,
    ownedSkins,
    equippedSkin,
    progressionSnapshot,
  ];

  static const String music = 'colorfun.music';
  static const String sfx = 'colorfun.sfx';
  static const String haptics = 'colorfun.haptics';
  static const String seenTutorial = 'colorfun.seenTutorial';
  static const String colorSymbols = 'colorfun.colorSymbols';
}

/// Disk-backed [ProgressRepository].
///
/// Reads never touch the platform channel: [load] copies everything into
/// memory once during the loading screen and mutations write through. A getter
/// that awaited would force every overlay to be a `FutureBuilder`.
class SharedPreferencesProgressRepository
    implements EngagementProgressRepository {
  SharedPreferences? _prefs;

  int _bestScore = 0;
  int _stars = 0;
  final Set<String> _ownedSkins = <String>{defaultSkin.id};
  String _equippedSkin = defaultSkin.id;
  ProgressSnapshot _progressSnapshot = ProgressSnapshot.initial;

  @override
  Future<void> load() async {
    _prefs = await _openPrefs();
    _bestScore = _readCount(_Keys.bestScore);
    _stars = _readCount(_Keys.stars);

    _ownedSkins
      ..clear()
      ..addAll(_readStringList(_Keys.ownedSkins))
      // The default skin is owned unconditionally, including on a store that
      // was wiped or written by a build that did not persist it yet.
      ..add(defaultSkin.id);

    final String? stored = _readString(_Keys.equippedSkin);
    // An equipped-but-not-owned id can only come from a corrupt or
    // hand-edited store; falling back keeps the ball visible either way.
    _equippedSkin =
        stored != null && _ownedSkins.contains(stored)
            ? stored
            : defaultSkin.id;

    _progressSnapshot = _readProgressSnapshot();
  }

  @override
  int get bestScore => _bestScore;

  @override
  Future<bool> submitScore(int score) async {
    if (score <= _bestScore) return false;
    _bestScore = score;
    await _write(() => _prefs?.setInt(_Keys.bestScore, score));
    return true;
  }

  @override
  int get stars => _stars;

  @override
  Future<void> addStars(int amount) async {
    // Negative amounts would make this a back door around spendStars' balance
    // check, so they are dropped rather than clamped into a debit.
    if (amount <= 0) return;
    _stars += amount;
    await _write(() => _prefs?.setInt(_Keys.stars, _stars));
  }

  @override
  Future<bool> spendStars(int amount) async {
    if (amount < 0) return false;
    if (amount > _stars) return false;
    if (amount == 0) return true;
    _stars -= amount;
    await _write(() => _prefs?.setInt(_Keys.stars, _stars));
    return true;
  }

  @override
  Set<String> get ownedSkins => Set<String>.unmodifiable(_ownedSkins);

  @override
  Future<void> unlockSkin(String id) async {
    if (!_ownedSkins.add(id)) return;
    await _write(
      () => _prefs?.setStringList(_Keys.ownedSkins, _ownedSkins.toList()),
    );
  }

  @override
  String get equippedSkin => _equippedSkin;

  @override
  Future<void> equipSkin(String id) async {
    if (_equippedSkin == id) return;
    _equippedSkin = id;
    await _write(() => _prefs?.setString(_Keys.equippedSkin, id));
  }

  @override
  ProgressSnapshot get progressSnapshot => _progressSnapshot;

  @override
  Future<ProgressSnapshot> recordProgress(ProgressUpdate update) async {
    _progressSnapshot = _progressSnapshot.applying(update);
    final String encoded = jsonEncode(_progressSnapshot.toJson());
    await _write(() => _prefs?.setString(_Keys.progressionSnapshot, encoded));
    return _progressSnapshot;
  }

  /// Wipes progress only. Audio/haptics preferences survive: a player tapping
  /// "reset progress" is asking to start the climb again, not to have their
  /// music turned back on in a quiet room.
  @override
  Future<void> resetAll() async {
    _bestScore = 0;
    _stars = 0;
    _ownedSkins
      ..clear()
      ..add(defaultSkin.id);
    _equippedSkin = defaultSkin.id;
    _progressSnapshot = ProgressSnapshot.initial;
    await _write(() async {
      for (final String key in _Keys.progress) {
        await _prefs?.remove(key);
      }
    });
  }

  int _readCount(String key) {
    final int? value = _readTyped<int>(() => _prefs?.getInt(key));
    // A negative count is corrupt by definition; treat it as absent.
    return value == null || value < 0 ? 0 : value;
  }

  String? _readString(String key) {
    final String? value = _readTyped<String>(() => _prefs?.getString(key));
    return value == null || value.isEmpty ? null : value;
  }

  List<String> _readStringList(String key) =>
      _readTyped<List<String>>(() => _prefs?.getStringList(key)) ??
      const <String>[];

  ProgressSnapshot _readProgressSnapshot() {
    final String? encoded = _readString(_Keys.progressionSnapshot);
    if (encoded == null) return ProgressSnapshot.initial;
    try {
      return ProgressSnapshot.fromJson(jsonDecode(encoded));
    } catch (_) {
      return ProgressSnapshot.initial;
    }
  }
}

/// Disk-backed [SettingsRepository]. Same cache-then-write-through shape as
/// [SharedPreferencesProgressRepository].
class SharedPreferencesSettingsRepository implements SettingsRepository {
  SharedPreferences? _prefs;

  // Everything on by default: a first-time player should hear and feel the
  // game, and both toggles are one tap away in settings.
  bool _music = true;
  bool _sfx = true;
  bool _haptics = true;
  bool _seenTutorial = false;
  bool _colorSymbols = false;

  @override
  Future<void> load() async {
    _prefs = await _openPrefs();
    _music = _readFlag(_Keys.music, fallback: true);
    _sfx = _readFlag(_Keys.sfx, fallback: true);
    _haptics = _readFlag(_Keys.haptics, fallback: true);
    _seenTutorial = _readFlag(_Keys.seenTutorial, fallback: false);
    _colorSymbols = _readFlag(_Keys.colorSymbols, fallback: false);
  }

  @override
  bool get music => _music;

  @override
  Future<void> setMusic(bool value) async {
    _music = value;
    await _write(() => _prefs?.setBool(_Keys.music, value));
  }

  @override
  bool get sfx => _sfx;

  @override
  Future<void> setSfx(bool value) async {
    _sfx = value;
    await _write(() => _prefs?.setBool(_Keys.sfx, value));
  }

  @override
  bool get haptics => _haptics;

  @override
  Future<void> setHaptics(bool value) async {
    _haptics = value;
    await _write(() => _prefs?.setBool(_Keys.haptics, value));
  }

  @override
  bool get colorSymbols => _colorSymbols;

  @override
  Future<void> setColorSymbols(bool value) async {
    _colorSymbols = value;
    await _write(() => _prefs?.setBool(_Keys.colorSymbols, value));
  }

  @override
  bool get hasSeenTutorial => _seenTutorial;

  @override
  Future<void> markTutorialSeen() async {
    if (_seenTutorial) return;
    _seenTutorial = true;
    await _write(() => _prefs?.setBool(_Keys.seenTutorial, true));
  }

  bool _readFlag(String key, {required bool fallback}) =>
      _readTyped<bool>(() => _prefs?.getBool(key)) ?? fallback;
}

/// Opens the store, or returns null if the platform side is unavailable or the
/// stored blob is unreadable. Loading must never throw: a broken preferences
/// file has to degrade to "fresh install", not to a black screen on launch.
Future<SharedPreferences?> _openPrefs() async {
  try {
    return await SharedPreferences.getInstance();
  } catch (_) {
    return null;
  }
}

/// Runs a typed read, treating a value stored under the wrong type as absent.
T? _readTyped<T>(T? Function() read) {
  try {
    return read();
  } catch (_) {
    return null;
  }
}

/// Persists through [write], swallowing storage failures. The in-memory cache
/// is already updated by the time this runs, so a failed write costs the player
/// the value on next launch but never interrupts the run in progress.
Future<void> _write(Future<void>? Function() write) async {
  try {
    await write();
  } catch (_) {
    // Intentionally ignored — see doc comment.
  }
}
