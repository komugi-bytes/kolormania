import 'package:colorfun/data/in_memory_repositories.dart';
import 'package:colorfun/data/progress_repository.dart';
import 'package:colorfun/data/settings_repository.dart';
import 'package:colorfun/data/skins.dart';
import 'package:flutter_test/flutter_test.dart';

import 'repository_behaviour.dart';

void main() {
  group('InMemoryProgressRepository', () {
    runProgressRepositoryBehaviour(
      create: () async {
        final ProgressRepository repo = InMemoryProgressRepository();
        await repo.load();
        return repo;
      },
      // Nothing outlives the object, so a "restart" is the same instance.
      restart: (ProgressRepository current) async => current,
    );

    test('seed values are for previews and are sanitised', () async {
      final ProgressRepository repo = InMemoryProgressRepository(
        bestScore: -4,
        stars: -1,
        ownedSkins: <String>{'ember'},
        equippedSkin: 'ember',
      );
      await repo.load();

      expect(repo.bestScore, 0);
      expect(repo.stars, 0);
      expect(repo.ownedSkins, <String>{defaultSkin.id, 'ember'});
      expect(repo.equippedSkin, 'ember');
    });

    test('a seeded equipped skin that is not owned falls back', () async {
      final ProgressRepository repo = InMemoryProgressRepository(
        equippedSkin: 'quasar',
      );

      expect(repo.equippedSkin, defaultSkin.id);
    });
  });

  group('InMemorySettingsRepository', () {
    runSettingsRepositoryBehaviour(
      create: () async {
        final SettingsRepository repo = InMemorySettingsRepository();
        await repo.load();
        return repo;
      },
      restart: (SettingsRepository current) async => current,
    );
  });

  group('InMemory repositories', () {
    runResetIsolationBehaviour(
      create: () async {
        final ProgressRepository progress = InMemoryProgressRepository();
        final SettingsRepository settings = InMemorySettingsRepository();
        await progress.load();
        await settings.load();
        return (progress, settings);
      },
      restart: (RepositoryPair current) async => current,
    );
  });
}
