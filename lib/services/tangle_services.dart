import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'package:tangle/core/release_flags.dart';
import 'package:tangle/progression/player_progress.dart';
import 'package:tangle/progression/player_save.dart';
import 'package:tangle/progression/save_store.dart';
import 'package:tangle/services/ad_gateway.dart';
import 'package:tangle/services/ad_policy.dart';
import 'package:tangle/services/analytics.dart';
import 'package:tangle/services/audio.dart';
import 'package:tangle/services/catalog.dart';
import 'package:tangle/services/firebase_analytics_sink.dart';
import 'package:tangle/services/haptics.dart';
import 'package:tangle/services/rewards.dart';

/// The shell's handles for save, audio, analytics, and the ad/store seams.
///
/// Rules are not constructed here. A round stays on the playfield.
class TangleServices {
  TangleServices({
    PlayerProgress? progress,
    Analytics? analytics,
    AdGateway? ads,
    AudioDirector? audio,
    StoreGateway? store,
    AdPolicy? adPolicy,
    RewardService? rewards,
    AdSession? adSession,
    HapticDirector? haptics,
    bool trackSession = true,
  }) : progress = progress ?? PlayerProgress(),
       haptics = haptics ?? HapticDirector(),
       analytics = analytics ?? createAnalytics(),
       audio = audio ?? AudioDirector(),
       adPolicy = adPolicy ?? const AdPolicy(),
       rewards = rewards ?? const RewardService(),
       adSession = adSession ?? AdSession(),
       ads =
           ads ?? LocalAdGateway(analytics: analytics ?? const NoOpAnalytics()),
       store =
           store ??
           StoreGateway(analytics: analytics ?? const NoOpAnalytics()) {
    if (ads == null) {
      this.ads = LocalAdGateway(analytics: this.analytics);
    }
    if (store == null) {
      this.store = StoreGateway(analytics: this.analytics);
    }
    if (trackSession) {
      this.analytics.track(
        const AnalyticsEvent(name: AnalyticsEvent.sessionStarted),
      );
    }
  }

  final PlayerProgress progress;
  final Analytics analytics;
  AdGateway ads;
  final AudioDirector audio;
  final HapticDirector haptics;
  StoreGateway store;
  final AdPolicy adPolicy;
  final RewardService rewards;
  final AdSession adSession;

  /// Opens a file-backed profile when the platform can provide a directory.
  ///
  /// The widget tree does not wait on this. Until it returns, the in-memory
  /// defaults are what the menu shows.
  Future<void> attachPlatformSave() async {
    final SaveRepository repository = await openSaveRepository();
    progress.attachRepository(repository);
    await progress.load();
    audio.applySaved(
      music: progress.save.musicVolume,
      effects: progress.save.effectsVolume,
    );
    haptics.enabled = progress.save.hapticsOn;
    await _applyConsent();
  }

  /// True when a Firebase project is configured for this platform, so the
  /// first-launch question and the settings switch make sense.
  bool get analyticsAvailable {
    final Analytics current = analytics;
    return current is ConsentedAnalytics && current.available;
  }

  /// Stores the player's answer and starts or stops sending.
  Future<void> setAnalyticsConsent(bool granted) async {
    progress.setAnalyticsConsent(granted);
    await _applyConsent();
    if (granted) {
      analytics.track(
        const AnalyticsEvent(name: AnalyticsEvent.analyticsAllowed),
      );
    }
  }

  Future<void> _applyConsent() async {
    final Analytics current = analytics;
    if (current is ConsentedAnalytics) {
      await current.setAllowed(
        progress.save.analyticsConsent == AnalyticsConsent.granted,
      );
    }
  }

  void noteRoundStarted({String mode = 'endless'}) {
    adSession.noteRoundStarted();
    progress.noteRoundStart();
    analytics.track(
      AnalyticsEvent(name: AnalyticsEvent.gameStarted, mode: mode),
    );
  }

  void noteRoundFinished(RoundSettlement settlement) {
    adSession.noteRoundFinished();
    final result = settlement.result;
    analytics.track(
      AnalyticsEvent(
        name: AnalyticsEvent.gameFinished,
        score: result.score,
        durationSeconds: result.durationSeconds,
        difficultyStep: result.difficultyStep,
        mistakes: result.mistakes,
        mode: result.mode,
        level: settlement.levelAfter,
      ),
    );
    if (settlement.leveledUp) {
      analytics.track(
        AnalyticsEvent(
          name: AnalyticsEvent.levelUp,
          level: settlement.levelAfter,
        ),
      );
    }
    for (final String id in settlement.challengeIds) {
      analytics.track(
        AnalyticsEvent(
          name: AnalyticsEvent.challengeCompleted,
          rewardType: id,
          mode: result.mode,
          score: result.score,
        ),
      );
    }
    if (ReleaseFlags.realMoneyAndAds) {
      adSession.considerInterstitial(
        policy: adPolicy,
        adsRemoved: progress.save.adsRemoved,
        record: () {
          unawaited(ads.showInterstitial());
        },
      );
    }
  }
}

Future<SaveRepository> openSaveRepository() async {
  if (Platform.environment.containsKey('FLUTTER_TEST')) {
    return SaveRepository(MemorySaveStore());
  }
  try {
    final Directory directory = await getApplicationDocumentsDirectory();
    return SaveRepository(FileSaveStore(directory));
  } on Object catch (error) {
    debugPrint('Save directory unavailable, using memory: $error');
    return SaveRepository(MemorySaveStore());
  }
}

/// Local logging, plus Firebase when this platform has a configured project.
/// Firebase still sends nothing until the player says yes.
Analytics createAnalytics() {
  final options = FirebaseAnalyticsSink.optionsForPlatform();
  return ConsentedAnalytics(
    local: createLocalAnalytics(),
    sink: options == null ? null : FirebaseAnalyticsSink(options),
  );
}
