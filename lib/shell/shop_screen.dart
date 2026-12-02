import 'package:material_ui/material_ui.dart';

import 'package:tangle/core/release_flags.dart';
import 'package:tangle/progression/cosmetics.dart';
import 'package:tangle/progression/player_save.dart';
import 'package:tangle/progression/shop.dart';
import 'package:tangle/services/analytics.dart';
import 'package:tangle/services/audio.dart';
import 'package:tangle/services/catalog.dart';
import 'package:tangle/services/haptics.dart';
import 'package:tangle/shell/cosmetic_tile.dart';
import 'package:tangle/shell/strings.dart';
import 'package:tangle/shell/tangle_colors.dart';
import 'package:tangle/shell/tangle_page.dart';
import 'package:tangle/shell/tangle_primary_button.dart';
import 'package:tangle/shell/tangle_scope.dart';
import 'package:tangle/shell/tangle_widgets.dart';

/// Boosters and looks for coins. The euro catalog is included only when
/// [ReleaseFlags.realMoneyAndAds] is on.
class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Strings s = Strings.of(context);
    final services = TangleScope.watch(context);
    final PlayerSave save =
        services?.progress.save ?? const PlayerSave.initial();

    Widget boosterRow(BoosterItem item) {
      final int price = boosterPrice(item);
      final bool life = item == BoosterItem.secondChance;
      final int have = life ? save.secondChanceCharges : save.slowMotionCharges;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TangleCard(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: TangleColors.sky,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  life
                      ? Icons.favorite_rounded
                      : Icons.slow_motion_video_rounded,
                  color: TangleColors.cream,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      life ? s.secondChance : s.slow,
                      style: const TextStyle(
                        color: TangleColors.cream,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${life ? s.secondChanceDetail : s.slowDetail} ${s.youHave(have)}.',
                      style: const TextStyle(
                        color: TangleColors.mist,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _PriceButton(
                label: '$price',
                enabled: save.coins >= price && services != null,
                onPressed: () {
                  if (services?.progress.buyBoosterCharge(item) ?? false) {
                    services?.analytics.track(
                      AnalyticsEvent(
                        name: AnalyticsEvent.boosterBought,
                        rewardType: item.name,
                      ),
                    );
                    services?.audio.play(AudioCue.reward);
                    services?.haptics.fire(HapticCue.success);
                  }
                },
              ),
            ],
          ),
        ),
      );
    }

    return TanglePage(
      title: s.shop,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: <Widget>[
          SectionTitle(s.boosters),
          boosterRow(BoosterItem.secondChance),
          boosterRow(BoosterItem.slowMotion),
          for (final CosmeticSlot slot in CosmeticSlot.values) ...<Widget>[
            SectionTitle(slotTitle(s, slot)),
            for (final Cosmetic cosmetic in cosmeticCatalog)
              if (cosmetic.slot == slot && !cosmetic.ownedByDefault)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: CosmeticTile(
                    cosmetic: cosmetic,
                    action: _action(context, s, save, cosmetic),
                  ),
                ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
            child: Text(
              s.shopNote,
              style: const TextStyle(color: TangleColors.mist, fontSize: 13),
            ),
          ),
          if (ReleaseFlags.realMoneyAndAds) ...<Widget>[
            SectionTitle(s.store),
            const Text(
              'The store is not connected. Prices are catalog data. '
              'Remove-ads is a local flag until the store restores it. '
              'No subscriptions.',
              style: TextStyle(
                color: TangleColors.mist,
                fontSize: 14,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 12),
            for (final StoreProduct product in storeCatalog) ...<Widget>[
              Text(
                '${product.title} · ${product.priceLabel}',
                style: const TextStyle(
                  color: TangleColors.cream,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }

  Widget _action(
    BuildContext context,
    Strings s,
    PlayerSave save,
    Cosmetic cosmetic,
  ) {
    final services = TangleScope.maybeOf(context);
    if (save.owns(cosmetic.id)) {
      return Text(
        s.owned,
        style: const TextStyle(
          color: TangleColors.mint,
          fontWeight: FontWeight.w900,
        ),
      );
    }
    final int? price = cosmetic.coinPrice;
    if (price == null) {
      final int? level = cosmetic.unlockLevel;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.lock_rounded, color: TangleColors.grape, size: 18),
          const SizedBox(width: 4),
          Text(
            level == null ? s.store : s.unlockAtLevel(level),
            style: const TextStyle(
              color: TangleColors.grape,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      );
    }
    return _PriceButton(
      label: '$price',
      enabled: save.coins >= price && services != null,
      onPressed: () {
        final ShopResult result = buyCosmetic(save, cosmetic.id);
        if (!result.purchased || services == null) {
          return;
        }
        services.progress.replaceSave(selectCosmetic(result.save, cosmetic.id));
        services.analytics.track(
          AnalyticsEvent(
            name: AnalyticsEvent.cosmeticBought,
            rewardType: cosmetic.id,
          ),
        );
        services.audio.play(AudioCue.reward);
        services.haptics.fire(HapticCue.success);
      },
    );
  }
}

class _PriceButton extends StatelessWidget {
  const _PriceButton({
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      child: ChunkyButton(
        label: label,
        icon: Icons.monetization_on_rounded,
        tone: ButtonTone.sun,
        height: 40,
        fontSize: 14,
        onPressed: enabled ? onPressed : null,
      ),
    );
  }
}
