/// Rewarded-video boundary.
///
/// v1.0 ships [StubAdService]; no ad SDK is integrated. The point of the
/// interface is that the revive *state machine* exists now, because retrofitting
/// a mid-run respawn later is far more expensive than stubbing it today.
abstract class AdService {
  /// Whether a rewarded ad could be shown right now.
  bool get isRewardedReady;

  /// Shows the rewarded ad. Resolves true if the reward was earned (the player
  /// watched it through), false if they dismissed it early or it failed.
  Future<bool> showRewarded();
}

/// Always ready, always grants. Keeps the revive flow fully exercisable without
/// an ad network.
class StubAdService implements AdService {
  const StubAdService();

  @override
  bool get isRewardedReady => true;

  @override
  Future<bool> showRewarded() async => true;
}
