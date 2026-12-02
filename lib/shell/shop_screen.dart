import 'package:material_ui/material_ui.dart';

import 'package:tangle/core/release_flags.dart';
import 'package:tangle/progression/cosmetics.dart';
import 'package:tangle/progression/player_save.dart';
import 'package:tangle/progression/shop.dart';
import 'package:tangle/services/audio.dart';
import 'package:tangle/services/catalog.dart';
import 'package:tangle/shell/tangle_colors.dart';
import 'package:tangle/shell/tangle_page.dart';
import 'package:tangle/shell/tangle_scope.dart';

/// Coin cosmetics. The euro catalog is included only when
/// [ReleaseFlags.realMoneyAndAds] is on.
class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = TangleScope.watch(context);
    final save = services?.progress.save ?? const PlayerSave.initial();
    final List<Cosmetic> forCoins = <Cosmetic>[
      for (final Cosmetic cosmetic in cosmeticCatalog)
        if (cosmetic.soldForCoins) cosmetic,
    ];

    return TanglePage(
      title: 'Shop',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: <Widget>[
          Text(
            'Coins ${save.coins}',
            style: const TextStyle(
              color: TangleColors.cream,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Looks only. Nothing here changes score, speed, or lives.',
            style: TextStyle(color: TangleColors.mist, fontSize: 14),
          ),
          const SizedBox(height: 16),
          for (final Cosmetic cosmetic in forCoins) ...<Widget>[
            _CoinRow(
              cosmetic: cosmetic,
              owned: save.owns(cosmetic.id),
              onBuy: services == null
                  ? null
                  : () {
                      final ShopResult result = buyCosmetic(save, cosmetic.id);
                      if (!result.purchased) {
                        return;
                      }
                      services.progress.replaceSave(result.save);
                      services.audio.play(AudioCue.reward);
                    },
            ),
            const SizedBox(height: 8),
          ],
          if (ReleaseFlags.realMoneyAndAds) ...<Widget>[
            const SizedBox(height: 16),
            const Text(
              'Store',
              style: TextStyle(
                color: TangleColors.cream,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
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
}

class _CoinRow extends StatelessWidget {
  const _CoinRow({
    required this.cosmetic,
    required this.owned,
    required this.onBuy,
  });

  final Cosmetic cosmetic;
  final bool owned;
  final VoidCallback? onBuy;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF243140),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    cosmetic.name,
                    style: const TextStyle(
                      color: TangleColors.cream,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    cosmetic.detail,
                    style: const TextStyle(
                      color: TangleColors.mist,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (owned)
              const Text(
                'Owned',
                style: TextStyle(
                  color: TangleColors.coral,
                  fontWeight: FontWeight.w800,
                ),
              )
            else
              TextButton(
                onPressed: onBuy,
                child: Text('Buy ${cosmetic.coinPrice}'),
              ),
          ],
        ),
      ),
    );
  }
}
