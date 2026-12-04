/// Switches for a store build. Change a value here to bring a feature back.
///
/// [realMoney] shows the real-money shop (coin packs, bundles, remove-ads)
/// and "Restore purchases". Products appear only once the App Store or
/// Google Play returns a price for them, so a build without products set up
/// in the stores shows nothing.
///
/// [ads] covers interstitials, rewarded-ad buttons, and their copy. The
/// remove-ads product is listed only while [ads] is on.
abstract final class ReleaseFlags {
  static bool get realMoney => _realMoney;

  static const bool _realMoney = true;

  static bool get ads => _ads;

  static const bool _ads = false;
}
