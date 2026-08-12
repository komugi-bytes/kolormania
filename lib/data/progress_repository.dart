import 'progress_snapshot.dart';
export 'progress_snapshot.dart';

/// Persistent player progress: best score, star balance, owned/equipped skins.
///
/// Getters are synchronous reads off an in-memory cache that is warmed by
/// [load] during the loading screen, so UI never has to await. Mutations are
/// async because they write through to disk.
abstract class ProgressRepository {
  Future<void> load();

  int get bestScore;

  /// Records [score] and returns true if it beat the previous best (drives the
  /// "NEW BEST" state on the game over screen).
  Future<bool> submitScore(int score);

  int get stars;
  Future<void> addStars(int amount);

  /// Returns false and changes nothing if the balance is insufficient.
  Future<bool> spendStars(int amount);

  Set<String> get ownedSkins;
  Future<void> unlockSkin(String id);

  String get equippedSkin;
  Future<void> equipSkin(String id);

  Future<void> resetAll();
}

/// Progress repositories that support journey, collection, mission and
/// achievement persistence in addition to the original economy contract.
///
/// This is separate from [ProgressRepository] so lightweight legacy fakes that
/// implement the original contract remain source-compatible.
abstract class EngagementProgressRepository implements ProgressRepository {
  ProgressSnapshot get progressSnapshot;

  /// Applies one transaction. Totals and mission values are additive, scores
  /// and achievement tiers retain their maximum, and id sets are unioned.
  Future<ProgressSnapshot> recordProgress(ProgressUpdate update);
}

/// Makes the engagement API available from the app's existing
/// [ProgressRepository]-typed dependency. Unsupported legacy fakes degrade to
/// an empty snapshot instead of forcing unrelated tests to implement storage.
extension EngagementProgressAccess on ProgressRepository {
  ProgressSnapshot get progressSnapshot {
    final ProgressRepository repository = this;
    return repository is EngagementProgressRepository
        ? repository.progressSnapshot
        : ProgressSnapshot.initial;
  }

  Future<ProgressSnapshot> recordProgress(ProgressUpdate update) {
    final ProgressRepository repository = this;
    return repository is EngagementProgressRepository
        ? repository.recordProgress(update)
        : Future<ProgressSnapshot>.value(ProgressSnapshot.initial);
  }
}
