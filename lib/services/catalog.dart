import 'package:tangle/progression/cosmetics.dart';
import 'package:tangle/progression/player_save.dart';
import 'package:tangle/services/analytics.dart';

/// What a store product is. There is no subscription kind.
enum StoreProductKind { removeAds, coinPack, cosmetic }

/// A price in the catalog. Amounts are euro cents so they stay data.
class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.title,
    required this.kind,
    required this.priceCents,
    required this.consumable,
    this.coins,
    this.cosmeticId,
  });

  final String id;
  final String title;
  final StoreProductKind kind;
  final int priceCents;
  final bool consumable;
  final int? coins;
  final String? cosmeticId;

  String get priceLabel {
    final int euros = priceCents ~/ 100;
    final String cents = (priceCents % 100).toString().padLeft(2, '0');
    return '$euros.$cents EUR';
  }
}

/// Remove-ads, coin packs, and cosmetic themes. No subscriptions.
const List<StoreProduct> storeCatalog = <StoreProduct>[
  StoreProduct(
    id: 'remove_ads',
    title: 'Remove ads',
    kind: StoreProductKind.removeAds,
    priceCents: 399,
    consumable: false,
  ),
  StoreProduct(
    id: 'coins_small',
    title: 'Small coin pack',
    kind: StoreProductKind.coinPack,
    priceCents: 99,
    consumable: true,
    coins: 120,
  ),
  StoreProduct(
    id: 'coins_medium',
    title: 'Medium coin pack',
    kind: StoreProductKind.coinPack,
    priceCents: 299,
    consumable: true,
    coins: 400,
  ),
  StoreProduct(
    id: 'coins_large',
    title: 'Large coin pack',
    kind: StoreProductKind.coinPack,
    priceCents: 499,
    consumable: true,
    coins: 800,
  ),
  StoreProduct(
    id: 'theme_noir',
    title: 'Noir theme',
    kind: StoreProductKind.cosmetic,
    priceCents: 199,
    consumable: false,
    cosmeticId: CosmeticIds.themeNoir,
  ),
  StoreProduct(
    id: 'theme_lagoon',
    title: 'Lagoon theme',
    kind: StoreProductKind.cosmetic,
    priceCents: 299,
    consumable: false,
    cosmeticId: CosmeticIds.themeLagoon,
  ),
  StoreProduct(
    id: 'theme_solar',
    title: 'Solar theme',
    kind: StoreProductKind.cosmetic,
    priceCents: 399,
    consumable: false,
    cosmeticId: CosmeticIds.themeSolar,
  ),
];

StoreProduct? storeProductById(String id) {
  for (final StoreProduct product in storeCatalog) {
    if (product.id == id) {
      return product;
    }
  }
  return null;
}

/// Applies a purchase the store has already confirmed.
///
/// Remove-ads sets the local [PlayerSave.adsRemoved] flag. That flag is not
/// proof of purchase. A later store restore must overwrite it.
PlayerSave applyStorePurchase(PlayerSave save, StoreProduct product) {
  return switch (product.kind) {
    StoreProductKind.removeAds => save.copyWith(adsRemoved: true),
    StoreProductKind.coinPack => save.copyWith(
      coins: save.coins + (product.coins ?? 0),
    ),
    StoreProductKind.cosmetic => _unlock(save, product.cosmeticId),
  };
}

PlayerSave _unlock(PlayerSave save, String? id) {
  if (id == null || save.owns(id)) {
    return save;
  }
  return save.copyWith(
    unlockedCosmetics: <String>[...save.unlockedCosmetics, id],
  );
}

/// Store seam. Normal play does not complete purchases.
class StoreGateway {
  StoreGateway({this.completesPurchases = false, Analytics? analytics})
    : analytics = analytics ?? const NoOpAnalytics();

  final bool completesPurchases;
  final Analytics analytics;

  bool get connected => completesPurchases;

  PlayerSave? complete(PlayerSave save, StoreProduct product) {
    if (!completesPurchases) {
      return null;
    }
    final PlayerSave next = applyStorePurchase(save, product);
    analytics.track(
      AnalyticsEvent(
        name: AnalyticsEvent.purchaseCompleted,
        rewardType: product.id,
      ),
    );
    return next;
  }
}

/// Writes the flag a restore flow would send. The store is not called.
PlayerSave restoreAdsRemoved(PlayerSave save, {required bool owned}) {
  return save.copyWith(adsRemoved: owned);
}
