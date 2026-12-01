/// Cosmetic identifiers. Presentation code maps these to colors and shapes.
abstract final class CosmeticIds {
  static const String themeInk = 'theme.ink';
  static const String themeTide = 'theme.tide';
  static const String themeEmber = 'theme.ember';
  static const String themeNoir = 'theme.noir';
  static const String themeLagoon = 'theme.lagoon';
  static const String themeSolar = 'theme.solar';
  static const String skinClassic = 'skin.classic';
  static const String skinRound = 'skin.round';
  static const String skinDiamond = 'skin.diamond';
  static const String containerClassic = 'container.classic';
  static const String containerSlim = 'container.slim';
  static const String backgroundInk = 'background.ink';
  static const String backgroundStripe = 'background.stripe';
  static const String backgroundDots = 'background.dots';
}

enum CosmeticSlot { theme, objectSkin, container, background }

/// One shop or store item. [coinPrice] is null when the store catalog owns it.
class Cosmetic {
  const Cosmetic({
    required this.id,
    required this.slot,
    required this.name,
    required this.detail,
    this.coinPrice,
    this.ownedByDefault = false,
  });

  final String id;
  final CosmeticSlot slot;
  final String name;
  final String detail;
  final int? coinPrice;
  final bool ownedByDefault;

  bool get soldForCoins => coinPrice != null;
}

/// Starter looks plus a few coin unlocks. Store themes live in the catalog.
const List<Cosmetic> cosmeticCatalog = <Cosmetic>[
  Cosmetic(
    id: CosmeticIds.themeInk,
    slot: CosmeticSlot.theme,
    name: 'Ink',
    detail: 'The original dark field.',
    ownedByDefault: true,
  ),
  Cosmetic(
    id: CosmeticIds.themeTide,
    slot: CosmeticSlot.theme,
    name: 'Tide',
    detail: 'A cooler field. Sorting colors stay the same.',
    coinPrice: 40,
  ),
  Cosmetic(
    id: CosmeticIds.themeEmber,
    slot: CosmeticSlot.theme,
    name: 'Ember',
    detail: 'A warmer field. Sorting colors stay the same.',
    coinPrice: 60,
  ),
  Cosmetic(
    id: CosmeticIds.themeNoir,
    slot: CosmeticSlot.theme,
    name: 'Noir',
    detail: 'Store theme.',
  ),
  Cosmetic(
    id: CosmeticIds.themeLagoon,
    slot: CosmeticSlot.theme,
    name: 'Lagoon',
    detail: 'Store theme.',
  ),
  Cosmetic(
    id: CosmeticIds.themeSolar,
    slot: CosmeticSlot.theme,
    name: 'Solar',
    detail: 'Store theme.',
  ),
  Cosmetic(
    id: CosmeticIds.skinClassic,
    slot: CosmeticSlot.objectSkin,
    name: 'Classic',
    detail: 'Rounded blocks.',
    ownedByDefault: true,
  ),
  Cosmetic(
    id: CosmeticIds.skinRound,
    slot: CosmeticSlot.objectSkin,
    name: 'Round',
    detail: 'Circular objects.',
    coinPrice: 20,
  ),
  Cosmetic(
    id: CosmeticIds.skinDiamond,
    slot: CosmeticSlot.objectSkin,
    name: 'Diamond',
    detail: 'Diamond objects.',
    coinPrice: 30,
  ),
  Cosmetic(
    id: CosmeticIds.containerClassic,
    slot: CosmeticSlot.container,
    name: 'Open bin',
    detail: 'The original containers.',
    ownedByDefault: true,
  ),
  Cosmetic(
    id: CosmeticIds.containerSlim,
    slot: CosmeticSlot.container,
    name: 'Slim bin',
    detail: 'A thinner rim. The hit target does not change.',
    coinPrice: 20,
  ),
  Cosmetic(
    id: CosmeticIds.backgroundInk,
    slot: CosmeticSlot.background,
    name: 'Plain',
    detail: 'A quiet belt.',
    ownedByDefault: true,
  ),
  Cosmetic(
    id: CosmeticIds.backgroundStripe,
    slot: CosmeticSlot.background,
    name: 'Stripes',
    detail: 'Extra belt stripes.',
    coinPrice: 15,
  ),
  Cosmetic(
    id: CosmeticIds.backgroundDots,
    slot: CosmeticSlot.background,
    name: 'Dots',
    detail: 'A dotted belt.',
    coinPrice: 15,
  ),
];

const List<String> defaultUnlockedCosmetics = <String>[
  CosmeticIds.themeInk,
  CosmeticIds.skinClassic,
  CosmeticIds.containerClassic,
  CosmeticIds.backgroundInk,
];

Cosmetic? cosmeticById(String id) {
  for (final Cosmetic cosmetic in cosmeticCatalog) {
    if (cosmetic.id == id) {
      return cosmetic;
    }
  }
  return null;
}
