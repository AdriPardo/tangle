import 'package:tangle/progression/cosmetics.dart';
import 'package:tangle/progression/player_save.dart';

/// Why a coin purchase did not change the save.
enum ShopDenial { none, unknown, alreadyOwned, notForCoins, cannotAfford }

class ShopResult {
  const ShopResult(this.save, this.denial);

  final PlayerSave save;
  final ShopDenial denial;

  bool get purchased => denial == ShopDenial.none;
}

/// Spends coins on a cosmetic. This function cannot see a round, so a
/// purchase cannot change points or lives.
ShopResult buyCosmetic(PlayerSave save, String id) {
  final Cosmetic? cosmetic = cosmeticById(id);
  if (cosmetic == null) {
    return ShopResult(save, ShopDenial.unknown);
  }
  if (save.owns(id)) {
    return ShopResult(save, ShopDenial.alreadyOwned);
  }
  final int? price = cosmetic.coinPrice;
  if (price == null) {
    return ShopResult(save, ShopDenial.notForCoins);
  }
  if (save.coins < price) {
    return ShopResult(save, ShopDenial.cannotAfford);
  }
  return ShopResult(
    save.copyWith(
      coins: save.coins - price,
      unlockedCosmetics: <String>[...save.unlockedCosmetics, id],
    ),
    ShopDenial.none,
  );
}

/// Selects an owned cosmetic. An unowned id leaves the save unchanged.
PlayerSave selectCosmetic(PlayerSave save, String id) {
  final Cosmetic? cosmetic = cosmeticById(id);
  if (cosmetic == null || !save.owns(id)) {
    return save;
  }
  return switch (cosmetic.slot) {
    CosmeticSlot.theme => save.copyWith(selectedTheme: id),
    CosmeticSlot.objectSkin => save.copyWith(selectedObjectSkin: id),
    CosmeticSlot.container => save.copyWith(selectedContainer: id),
    CosmeticSlot.background => save.copyWith(selectedBackground: id),
  };
}

/// Booster charges for sale with coins.
enum BoosterItem { secondChance, slowMotion }

int boosterPrice(BoosterItem item) {
  return switch (item) {
    BoosterItem.secondChance => 80,
    BoosterItem.slowMotion => 50,
  };
}

/// Buys one booster charge with coins.
ShopResult buyBooster(PlayerSave save, BoosterItem item) {
  final int price = boosterPrice(item);
  if (save.coins < price) {
    return ShopResult(save, ShopDenial.cannotAfford);
  }
  return ShopResult(switch (item) {
    BoosterItem.secondChance => save.copyWith(
      coins: save.coins - price,
      secondChanceCharges: save.secondChanceCharges + 1,
    ),
    BoosterItem.slowMotion => save.copyWith(
      coins: save.coins - price,
      slowMotionCharges: save.slowMotionCharges + 1,
    ),
  }, ShopDenial.none);
}
