/// Switches for a store build. Change a value here to bring a feature back.
///
/// [realMoneyAndAds] covers the euro catalog, the "store is not connected"
/// notice, interstitial copy, rewarded-ad buttons, and interstitial calls.
/// The coin cosmetic shop does not read it. Leave it false until StoreKit
/// and an ads SDK actually complete purchases and placements.
abstract final class ReleaseFlags {
  static bool get realMoneyAndAds => _realMoneyAndAds;

  static const bool _realMoneyAndAds = false;
}
