/// When an ad is allowed. This is pure data. It does not show anything.
class AdPolicy {
  const AdPolicy({this.interstitialEveryRounds = 2})
    : assert(
        interstitialEveryRounds > 0,
        'interstitialEveryRounds must be positive',
      );

  /// Finished rounds required since the previous interstitial.
  final int interstitialEveryRounds;

  /// Rewarded placements are opt-in and never run while a round is in progress.
  bool allowRewarded({required bool optedIn, required bool duringRound}) {
    return optedIn && !duringRound;
  }

  /// Interstitials only between rounds, never at cold start, never during a
  /// round, never twice in a row, and never inside the frequency cap.
  /// [adsRemoved] hides them. Rewarded placements stay optional.
  bool allowInterstitial({
    required bool duringRound,
    required bool betweenRounds,
    required bool coldStart,
    required bool previousWasInterstitial,
    required int roundsSinceInterstitial,
    required bool adsRemoved,
  }) {
    if (adsRemoved || coldStart || duringRound || !betweenRounds) {
      return false;
    }
    if (previousWasInterstitial) {
      return false;
    }
    if (roundsSinceInterstitial < interstitialEveryRounds) {
      return false;
    }
    return true;
  }
}

/// Counts the gaps the policy reads. The shell updates it. The round does not.
class AdSession {
  bool coldStart = true;
  bool duringRound = false;
  bool previousWasInterstitial = false;
  int roundsSinceInterstitial = 0;

  void noteRoundStarted() {
    coldStart = false;
    duringRound = true;
  }

  void noteRoundFinished() {
    duringRound = false;
    roundsSinceInterstitial += 1;
  }

  /// Asks the policy and, when allowed, records one interstitial.
  ///
  /// A denied between-rounds opportunity clears the back-to-back flag so the
  /// following gap can qualify. Cold start and mid-round calls do not.
  bool considerInterstitial({
    required AdPolicy policy,
    required bool adsRemoved,
    required void Function() record,
  }) {
    final bool betweenRounds = !duringRound;
    final bool allowed = policy.allowInterstitial(
      duringRound: duringRound,
      betweenRounds: betweenRounds,
      coldStart: coldStart,
      previousWasInterstitial: previousWasInterstitial,
      roundsSinceInterstitial: roundsSinceInterstitial,
      adsRemoved: adsRemoved,
    );
    if (!allowed) {
      if (!coldStart && betweenRounds) {
        previousWasInterstitial = false;
      }
      return false;
    }
    previousWasInterstitial = true;
    roundsSinceInterstitial = 0;
    record();
    return true;
  }
}
