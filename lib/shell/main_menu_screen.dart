import 'package:material_ui/material_ui.dart';

import 'package:tangle/core/product_info.dart';
import 'package:tangle/core/route_names.dart';
import 'package:tangle/services/analytics.dart';
import 'package:tangle/services/audio.dart';
import 'package:tangle/services/tangle_services.dart';
import 'package:tangle/shell/tangle_colors.dart';
import 'package:tangle/shell/tangle_primary_button.dart';
import 'package:tangle/shell/tangle_scope.dart';

/// Title, tagline, daily reward, and the routes a player can open.
class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final double titleSize = (width * 0.13).clamp(44.0, 72.0);
    final double taglineSize = (width * 0.045).clamp(16.0, 22.0);
    final double horizontal = width < 360 ? 20.0 : 32.0;
    final TangleServices? services = TangleScope.watch(context);

    return Scaffold(
      backgroundColor: TangleColors.ink,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(horizontal, 24, horizontal, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      ProductInfo.name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: TangleColors.cream,
                        fontSize: titleSize,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      ProductInfo.tagline,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: TangleColors.mist,
                        fontSize: taglineSize,
                        fontWeight: FontWeight.w400,
                        height: 1.35,
                      ),
                    ),
                    if (services != null) ...<Widget>[
                      const SizedBox(height: 20),
                      Text(
                        'Coins ${services.progress.save.coins}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: TangleColors.cream,
                          fontSize: taglineSize,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _DailyReward(services: services),
                    ],
                  ],
                ),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TangleSecondaryButton(
                              label: 'Challenges',
                              onPressed: () {
                                Navigator.of(context)
                                    .pushNamed(RouteNames.challenges);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TangleSecondaryButton(
                              label: 'Shop',
                              onPressed: () {
                                Navigator.of(context)
                                    .pushNamed(RouteNames.shop);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TangleSecondaryButton(
                              label: 'Collection',
                              onPressed: () {
                                Navigator.of(context)
                                    .pushNamed(RouteNames.collection);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TangleSecondaryButton(
                              label: 'Settings',
                              onPressed: () {
                                Navigator.of(context)
                                    .pushNamed(RouteNames.settings);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TanglePrimaryButton(
                        label: 'Play',
                        onPressed: () {
                          Navigator.of(context).pushNamed(RouteNames.gameplay);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailyReward extends StatelessWidget {
  const _DailyReward({required this.services});

  final TangleServices services;

  @override
  Widget build(BuildContext context) {
    final bool available = services.progress.dailyAvailable();
    final int preview = services.progress.dailyPreview();
    final TextStyle style = TextStyle(
      color: TangleColors.mist,
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );
    if (!available) {
      return Text(
        'Daily reward claimed',
        textAlign: TextAlign.center,
        style: style,
      );
    }
    return Column(
      children: <Widget>[
        Text(
          'Daily · $preview coins',
          textAlign: TextAlign.center,
          style: style,
        ),
        TextButton(
          onPressed: () {
            final int coins = services.progress.claimDaily();
            if (coins <= 0) {
              return;
            }
            services.audio.play(AudioCue.reward);
            services.analytics.track(
              const AnalyticsEvent(
                name: AnalyticsEvent.rewardClaimed,
                rewardType: 'daily',
              ),
            );
          },
          child: const Text('Claim'),
        ),
      ],
    );
  }
}
