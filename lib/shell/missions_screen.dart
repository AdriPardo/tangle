import 'package:material_ui/material_ui.dart';

import 'package:tangle/progression/player_progress.dart';
import 'package:tangle/services/analytics.dart';
import 'package:tangle/services/audio.dart';
import 'package:tangle/services/haptics.dart';
import 'package:tangle/shell/strings.dart';
import 'package:tangle/shell/tangle_colors.dart';
import 'package:tangle/shell/tangle_page.dart';
import 'package:tangle/shell/tangle_primary_button.dart';
import 'package:tangle/shell/tangle_scope.dart';
import 'package:tangle/shell/tangle_widgets.dart';

/// Today's three missions, their progress, and the claim buttons.
class MissionsScreen extends StatelessWidget {
  const MissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Strings s = Strings.of(context);
    final services = TangleScope.watch(context);
    final PlayerProgress? progress = services?.progress;
    final List<MissionStatus> list = progress?.missions() ?? <MissionStatus>[];

    return TanglePage(
      title: s.missions,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Text(
              s.missionsSubtitle,
              style: const TextStyle(
                color: TangleColors.mist,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          for (final MissionStatus mission in list) ...<Widget>[
            TangleCard(
              border: mission.claimable ? TangleColors.sun : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        mission.claimed
                            ? Icons.check_circle_rounded
                            : Icons.flag_rounded,
                        color: mission.claimed
                            ? TangleColors.mint
                            : TangleColors.sorting[mission.slot * 2 % 5],
                        size: 28,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          s.missionTitle(mission.definition),
                          style: const TextStyle(
                            color: TangleColors.cream,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const CoinIcon(size: 18),
                      const SizedBox(width: 4),
                      Text(
                        '${mission.definition.rewardCoins}',
                        style: const TextStyle(
                          color: TangleColors.cream,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: ProgressBar(
                          value: mission.progress / mission.definition.target,
                          color: mission.complete
                              ? TangleColors.mint
                              : TangleColors.sky,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${mission.progress} / ${mission.definition.target}',
                        style: const TextStyle(
                          color: TangleColors.mist,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  if (mission.claimable) ...<Widget>[
                    const SizedBox(height: 12),
                    ChunkyButton(
                      label: s.claim,
                      icon: Icons.redeem_rounded,
                      tone: ButtonTone.mint,
                      height: 44,
                      fontSize: 16,
                      onPressed: () {
                        final int coins =
                            progress?.claimMission(mission.slot) ?? 0;
                        if (coins > 0) {
                          services?.analytics.track(
                            AnalyticsEvent(
                              name: AnalyticsEvent.missionClaimed,
                              rewardType: mission.definition.kind.name,
                            ),
                          );
                          services?.audio.play(AudioCue.reward);
                          services?.haptics.fire(HapticCue.milestone);
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
