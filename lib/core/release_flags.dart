/// Switches for a store build. Change a value here to bring a feature back.
///
/// [ads] covers AdMob: rewarded buttons on the results screen, interstitials
/// between rounds, and the ads privacy entry in settings. Ads only run on
/// Android and iOS, and only after the consent flow (UMP, then ATT on iOS).
///
/// [realMoney] covers the euro catalog and restoring purchases. The coin
/// cosmetic shop does not read either flag.
abstract final class ReleaseFlags {
  static bool get ads => _ads;

  static const bool _ads = true;

  static bool get realMoney => _realMoney;

  static const bool _realMoney = false;
}
