import 'package:colorfun/data/progress_repository.dart';
import 'package:colorfun/data/settings_repository.dart';
import 'package:colorfun/data/shared_preferences_repositories.dart';
import 'package:colorfun/data/skins.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'repository_behaviour.dart';

Future<ProgressRepository> _loadProgress() async {
  final ProgressRepository repo = SharedPreferencesProgressRepository();
  await repo.load();
  return repo;
}

Future<SettingsRepository> _loadSettings() async {
  final SettingsRepository repo = SharedPreferencesSettingsRepository();
  await repo.load();
  return repo;
}

/// Drops the plugin's static instance so the next [SharedPreferences.getInstance]
/// re-reads the store — the closest a unit test gets to a cold app start.
void _simulateKill() => SharedPreferences.resetStatic();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('SharedPreferencesProgressRepository', () {
    runProgressRepositoryBehaviour(
      create: _loadProgress,
      restart: (ProgressRepository current) async {
        _simulateKill();
        return _loadProgress();
      },
    );
  });

  group('SharedPreferencesSettingsRepository', () {
    runSettingsRepositoryBehaviour(
      create: _loadSettings,
      restart: (SettingsRepository current) async {
        _simulateKill();
        return _loadSettings();
      },
    );
  });

  group('SharedPreferences repositories', () {
    runResetIsolationBehaviour(
      create: () async => (await _loadProgress(), await _loadSettings()),
      restart: (RepositoryPair current) async {
        _simulateKill();
        return (await _loadProgress(), await _loadSettings());
      },
    );
  });

  group('SharedPreferencesProgressRepository storage', () {
    test('writes namespaced keys only', () async {
      final ProgressRepository repo = await _loadProgress();
      await repo.submitScore(9);
      await repo.addStars(4);
      await repo.unlockSkin('ember');
      await repo.equipSkin('ember');

      _simulateKill();
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      expect(prefs.getKeys(), isNotEmpty);
      expect(
        prefs.getKeys().every((String key) => key.startsWith('colorfun.')),
        isTrue,
        reason: 'un-namespaced keys risk colliding with other plugins',
      );
    });

    test('resetAll removes the progress keys from the store', () async {
      final ProgressRepository repo = await _loadProgress();
      await repo.submitScore(9);
      await repo.addStars(4);
      await repo.resetAll();

      _simulateKill();
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      expect(prefs.getKeys(), isEmpty);
    });

    test('a settings toggle is not removed by resetting progress', () async {
      final SettingsRepository settings = await _loadSettings();
      await settings.setMusic(false);
      final ProgressRepository progress = await _loadProgress();
      await progress.resetAll();

      _simulateKill();
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      expect(prefs.getBool('colorfun.music'), isFalse);
    });
  });

  group('SharedPreferencesProgressRepository corrupt store', () {
    test('values stored under the wrong type fall back to defaults', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'colorfun.bestScore': 'seventeen',
        'colorfun.stars': true,
        'colorfun.ownedSkins': <int>[1, 2],
        'colorfun.equippedSkin': 42,
      });

      final ProgressRepository repo = await _loadProgress();

      expect(repo.bestScore, 0);
      expect(repo.stars, 0);
      expect(repo.ownedSkins, <String>{defaultSkin.id});
      expect(repo.equippedSkin, defaultSkin.id);
    });

    test('negative counts are treated as absent', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'colorfun.bestScore': -3,
        'colorfun.stars': -50,
      });

      final ProgressRepository repo = await _loadProgress();

      expect(repo.bestScore, 0);
      expect(repo.stars, 0);
    });

    test(
      'an equipped skin that is not owned falls back to the default',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'colorfun.ownedSkins': <String>['ember'],
          'colorfun.equippedSkin': 'halo',
        });

        final ProgressRepository repo = await _loadProgress();

        expect(repo.ownedSkins, <String>{defaultSkin.id, 'ember'});
        expect(repo.equippedSkin, defaultSkin.id);
      },
    );

    test('an empty equipped skin falls back to the default', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'colorfun.equippedSkin': '',
      });

      final ProgressRepository repo = await _loadProgress();

      expect(repo.equippedSkin, defaultSkin.id);
    });

    test(
      'a skin id dropped from the catalog is kept but resolves safely',
      () async {
        // The repository is deliberately catalog-agnostic: it stores whatever the
        // shop equipped, and skinById() is the layer that absorbs a catalog
        // change. Anything else would silently un-equip a skin on every rename.
        SharedPreferences.setMockInitialValues(<String, Object>{
          'colorfun.ownedSkins': <String>['legacy_neon'],
          'colorfun.equippedSkin': 'legacy_neon',
        });

        final ProgressRepository repo = await _loadProgress();

        expect(repo.equippedSkin, 'legacy_neon');
        expect(skinById(repo.equippedSkin), same(defaultSkin));
      },
    );
  });

  group('SharedPreferencesSettingsRepository corrupt store', () {
    test('flags stored under the wrong type fall back to defaults', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'colorfun.music': 'yes',
        'colorfun.sfx': 0,
        'colorfun.haptics': <String>['no'],
        'colorfun.seenTutorial': 'maybe',
      });

      final SettingsRepository repo = await _loadSettings();

      expect(repo.music, isTrue);
      expect(repo.sfx, isTrue);
      expect(repo.haptics, isTrue);
      expect(repo.hasSeenTutorial, isFalse);
    });
  });
}
