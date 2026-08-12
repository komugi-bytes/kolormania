/// Behavioural contract shared by the disk-backed repositories and the
/// in-memory fakes.
///
/// The fakes are what every other layer's tests and the widget previews run
/// against, so any divergence between them and the real thing shows up as a bug
/// that only reproduces on device. Running one suite against both makes that
/// divergence impossible to introduce silently.
library;

import 'package:colorfun/data/progress_repository.dart';
import 'package:colorfun/data/settings_repository.dart';
import 'package:colorfun/data/skins.dart';
import 'package:flutter_test/flutter_test.dart';

/// Builds a repository in its first-launch state.
typedef ProgressFactory = Future<ProgressRepository> Function();

/// Returns a repository reading the same store as [current], as if the app had
/// been killed and relaunched. In-memory implementations return [current].
typedef ProgressRestarter =
    Future<ProgressRepository> Function(ProgressRepository current);

typedef SettingsFactory = Future<SettingsRepository> Function();
typedef SettingsRestarter =
    Future<SettingsRepository> Function(SettingsRepository current);

typedef RepositoryPair = (ProgressRepository, SettingsRepository);
typedef PairFactory = Future<RepositoryPair> Function();
typedef PairRestarter = Future<RepositoryPair> Function(RepositoryPair current);

void runProgressRepositoryBehaviour({
  required ProgressFactory create,
  required ProgressRestarter restart,
}) {
  test(
    'first launch starts empty with the default skin owned and equipped',
    () async {
      final ProgressRepository repo = await create();

      expect(repo.bestScore, 0);
      expect(repo.stars, 0);
      expect(repo.ownedSkins, <String>{defaultSkin.id});
      expect(repo.equippedSkin, defaultSkin.id);
    },
  );

  test('submitScore reports a new best only when strictly beaten', () async {
    final ProgressRepository repo = await create();

    expect(await repo.submitScore(12), isTrue);
    expect(repo.bestScore, 12);

    expect(await repo.submitScore(12), isFalse, reason: 'tie is not a best');
    expect(await repo.submitScore(5), isFalse);
    expect(repo.bestScore, 12);

    expect(await repo.submitScore(13), isTrue);
    expect(repo.bestScore, 13);
  });

  test('submitScore ignores a negative score', () async {
    final ProgressRepository repo = await create();

    expect(await repo.submitScore(-1), isFalse);
    expect(repo.bestScore, 0);
  });

  test('addStars accumulates and ignores non-positive amounts', () async {
    final ProgressRepository repo = await create();

    await repo.addStars(7);
    await repo.addStars(3);
    expect(repo.stars, 10);

    await repo.addStars(0);
    await repo.addStars(-5);
    expect(repo.stars, 10, reason: 'addStars must not be a debit back door');
  });

  test(
    'spendStars refuses an insufficient balance and changes nothing',
    () async {
      final ProgressRepository repo = await create();
      await repo.addStars(40);

      expect(await repo.spendStars(41), isFalse);
      expect(repo.stars, 40);
    },
  );

  test('spendStars refuses a negative amount', () async {
    final ProgressRepository repo = await create();
    await repo.addStars(40);

    expect(await repo.spendStars(-10), isFalse);
    expect(repo.stars, 40);
  });

  test('spendStars allows spending the whole balance', () async {
    final ProgressRepository repo = await create();
    await repo.addStars(40);

    expect(await repo.spendStars(40), isTrue);
    expect(repo.stars, 0);
    expect(await repo.spendStars(1), isFalse);
  });

  test('ownedSkins cannot be mutated through the getter', () async {
    final ProgressRepository repo = await create();

    expect(() => repo.ownedSkins.add('smuggled'), throwsUnsupportedError);
    expect(repo.ownedSkins, <String>{defaultSkin.id});
  });

  test('progress survives a restart', () async {
    ProgressRepository repo = await create();
    await repo.submitScore(31);
    await repo.addStars(120);
    await repo.unlockSkin('ember');
    await repo.equipSkin('ember');

    repo = await restart(repo);

    expect(repo.bestScore, 31);
    expect(repo.stars, 120);
    expect(repo.ownedSkins, <String>{defaultSkin.id, 'ember'});
    expect(repo.equippedSkin, 'ember');
  });

  test('unlocking the same skin twice is a no-op', () async {
    final ProgressRepository repo = await create();

    await repo.unlockSkin('ember');
    await repo.unlockSkin('ember');

    expect(repo.ownedSkins, <String>{defaultSkin.id, 'ember'});
  });

  test(
    'resetAll returns to first-launch state and survives a restart',
    () async {
      ProgressRepository repo = await create();
      await repo.submitScore(42);
      await repo.addStars(500);
      await repo.unlockSkin('halo');
      await repo.equipSkin('halo');

      await repo.resetAll();

      expect(repo.bestScore, 0);
      expect(repo.stars, 0);
      expect(repo.ownedSkins, <String>{defaultSkin.id});
      expect(repo.equippedSkin, defaultSkin.id);

      repo = await restart(repo);

      expect(repo.bestScore, 0);
      expect(repo.stars, 0);
      expect(repo.ownedSkins, <String>{defaultSkin.id});
      expect(repo.equippedSkin, defaultSkin.id);
    },
  );
}

void runSettingsRepositoryBehaviour({
  required SettingsFactory create,
  required SettingsRestarter restart,
}) {
  test(
    'first launch has audio and haptics on and the tutorial unseen',
    () async {
      final SettingsRepository repo = await create();

      expect(repo.music, isTrue);
      expect(repo.sfx, isTrue);
      expect(repo.haptics, isTrue);
      expect(repo.colorSymbols, isFalse);
      expect(repo.hasSeenTutorial, isFalse);
    },
  );

  test('toggles are independent and survive a restart', () async {
    SettingsRepository repo = await create();
    await repo.setMusic(false);
    await repo.setSfx(true);
    await repo.setHaptics(false);
    await repo.setColorSymbols(true);

    repo = await restart(repo);

    expect(repo.music, isFalse);
    expect(repo.sfx, isTrue);
    expect(repo.haptics, isFalse);
    expect(repo.colorSymbols, isTrue);
  });

  test('markTutorialSeen sticks and is idempotent', () async {
    SettingsRepository repo = await create();
    await repo.markTutorialSeen();
    await repo.markTutorialSeen();

    repo = await restart(repo);

    expect(repo.hasSeenTutorial, isTrue);
  });
}

void runResetIsolationBehaviour({
  required PairFactory create,
  required PairRestarter restart,
}) {
  test('resetting progress leaves settings untouched', () async {
    RepositoryPair pair = await create();
    await pair.$1.addStars(80);
    await pair.$1.submitScore(19);
    await pair.$2.setMusic(false);
    await pair.$2.setHaptics(false);
    await pair.$2.markTutorialSeen();

    await pair.$1.resetAll();
    pair = await restart(pair);

    expect(pair.$1.stars, 0);
    expect(pair.$1.bestScore, 0);
    expect(pair.$2.music, isFalse);
    expect(pair.$2.haptics, isFalse);
    expect(pair.$2.hasSeenTutorial, isTrue);
  });
}
