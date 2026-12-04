import 'dart:io';

/// AdMob ids. Every empty production id falls back to Google's public test
/// id, so a build without real ids shows "Test Ad" creatives and earns
/// nothing, but never breaks AdMob policy.
///
/// To go live, create the app and the two ad units in AdMob (see
/// docs/admob-setup.md), paste the ids below, and replace the test app ids
/// in ios/Runner/Info.plist and android/app/src/main/AndroidManifest.xml.
abstract final class AdConfig {
  // Production ad units. Leave empty to keep test ads.
  static const String _androidInterstitial = '';
  static const String _androidRewarded = '';
  static const String _iosInterstitial = '';
  static const String _iosRewarded = '';

  // Google's public test units. Safe to load as often as you like.
  static const String testAndroidInterstitial =
      'ca-app-pub-3940256099942544/1033173712';
  static const String testAndroidRewarded =
      'ca-app-pub-3940256099942544/5224354917';
  static const String testIosInterstitial =
      'ca-app-pub-3940256099942544/4411468910';
  static const String testIosRewarded =
      'ca-app-pub-3940256099942544/1712485313';

  static bool get _ios => Platform.isIOS;

  static String get interstitialUnit => _ios
      ? _pick(_iosInterstitial, testIosInterstitial)
      : _pick(_androidInterstitial, testAndroidInterstitial);

  static String get rewardedUnit => _ios
      ? _pick(_iosRewarded, testIosRewarded)
      : _pick(_androidRewarded, testAndroidRewarded);

  /// True while this platform still uses a test unit.
  static bool get usingTestUnits => _ios
      ? _iosInterstitial.isEmpty || _iosRewarded.isEmpty
      : _androidInterstitial.isEmpty || _androidRewarded.isEmpty;

  static String _pick(String real, String test) => real.isEmpty ? test : real;
}
