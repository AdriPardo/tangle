/// Switches for a store build. Change a value here to bring a feature back.
///
/// [ads] covers AdMob: rewarded buttons on the results screen, interstitials
/// between rounds, and the ads privacy entry in settings. Ads only run on
/// Android and iOS, and only after the consent flow (UMP, then ATT on iOS).
///
/// [realMoney] shows the real-money shop (coin packs, bundles, remove-ads)
/// and "Restore purchases". Products appear only once the App Store or
/// Google Play returns a price for them, so a build without products set up
/// in the stores shows nothing. Remove-ads is listed only while [ads] is on.
///
/// Stays off until those products exist in the stores. The purchase code is
/// in the app either way.
abstract final class ReleaseFlags {
  static bool get ads => _ads;

  static const bool _ads = true;

  static bool get realMoney => _realMoney;

  static const bool _realMoney = false;
}
