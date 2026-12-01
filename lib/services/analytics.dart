import 'package:flutter/foundation.dart';

/// One analytics event. Fields that do not apply to the event stay null.
class AnalyticsEvent {
  const AnalyticsEvent({
    required this.name,
    this.score,
    this.durationSeconds,
    this.difficultyStep,
    this.mistakes,
    this.mode,
    this.rewardType,
  });

  static const String sessionStarted = 'session_started';
  static const String gameStarted = 'game_started';
  static const String gameFinished = 'game_finished';
  static const String comboReached = 'combo_reached';
  static const String challengeCompleted = 'challenge_completed';
  static const String rewardClaimed = 'reward_claimed';
  static const String adImpression = 'ad_impression';
  static const String adRewardCompleted = 'ad_reward_completed';
  static const String purchaseCompleted = 'purchase_completed';

  final String name;
  final int? score;
  final double? durationSeconds;
  final int? difficultyStep;
  final int? mistakes;
  final String? mode;
  final String? rewardType;
}

/// Leaf interface. Game rules do not import this, and this file does not
/// import an analytics vendor.
abstract interface class Analytics {
  void track(AnalyticsEvent event);
}

class NoOpAnalytics implements Analytics {
  const NoOpAnalytics();

  @override
  void track(AnalyticsEvent event) {}
}

/// Records events in memory and prints the name. There is no network call.
class DebugAnalytics implements Analytics {
  final List<AnalyticsEvent> events = <AnalyticsEvent>[];

  @override
  void track(AnalyticsEvent event) {
    events.add(event);
    debugPrint('analytics ${event.name}');
  }
}

Analytics createAnalytics() {
  if (kReleaseMode) {
    return const NoOpAnalytics();
  }
  return DebugAnalytics();
}
