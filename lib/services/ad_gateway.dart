import 'package:tangle/services/analytics.dart';

/// Records that an ad would have been shown.
///
/// There is no ad SDK in this build. [completeRewarded] is false for normal
/// play, so a rewarded placement never completes on its own and no fake ad
/// is presented. Tests pass a gateway with [completeRewarded] set.
abstract interface class AdGateway {
  /// True only for a debug or test double that can finish a rewarded placement.
  bool get offersRewardedPlacements;

  Future<bool> showRewarded({required String rewardType});

  Future<bool> showInterstitial();
}

class LocalAdGateway implements AdGateway {
  LocalAdGateway({Analytics? analytics, this.completeRewarded = false})
    : _analytics = analytics ?? const NoOpAnalytics();

  final Analytics _analytics;
  final bool completeRewarded;
  final List<String> shown = <String>[];

  @override
  bool get offersRewardedPlacements => completeRewarded;

  @override
  Future<bool> showRewarded({required String rewardType}) async {
    shown.add('rewarded:$rewardType');
    _analytics.track(
      AnalyticsEvent(name: AnalyticsEvent.adImpression, rewardType: rewardType),
    );
    if (!completeRewarded) {
      return false;
    }
    _analytics.track(
      AnalyticsEvent(
        name: AnalyticsEvent.adRewardCompleted,
        rewardType: rewardType,
      ),
    );
    return true;
  }

  @override
  Future<bool> showInterstitial() async {
    shown.add('interstitial');
    _analytics.track(const AnalyticsEvent(name: AnalyticsEvent.adImpression));
    return true;
  }
}
