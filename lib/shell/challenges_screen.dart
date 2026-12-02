import 'package:material_ui/material_ui.dart';

import 'package:tangle/progression/challenges.dart';
import 'package:tangle/shell/strings.dart';
import 'package:tangle/shell/tangle_colors.dart';
import 'package:tangle/shell/tangle_page.dart';
import 'package:tangle/shell/tangle_scope.dart';
import 'package:tangle/shell/tangle_widgets.dart';

/// The data-driven challenge list. Playing stays on the endless route.
class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Strings s = Strings.of(context);
    final completed =
        TangleScope.watch(context)?.progress.save.completedChallenges ??
        const <String>[];
    final Set<String> done = Set<String>.of(completed);

    return TanglePage(
      title: s.challenges,
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Row(
              children: <Widget>[
                Text(
                  '${done.length} / ${challengeCatalog.length}',
                  style: const TextStyle(
                    color: TangleColors.sun,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ProgressBar(
                    value: done.length / challengeCatalog.length,
                    color: TangleColors.sun,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: challengeCatalog.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(height: 8),
              itemBuilder: (BuildContext context, int index) {
                final ChallengeDefinition challenge = challengeCatalog[index];
                final bool complete = done.contains(challenge.id);
                return TangleCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  color: complete
                      ? const Color(0xFF1D3B45)
                      : TangleColors.surface,
                  border: complete ? TangleColors.mint : null,
                  child: Row(
                    children: <Widget>[
                      Icon(
                        complete
                            ? Icons.check_circle_rounded
                            : Icons.emoji_events_outlined,
                        color: complete ? TangleColors.mint : TangleColors.sun,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          s.challengeTitle(challenge),
                          style: const TextStyle(
                            color: TangleColors.cream,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (complete)
                        Text(
                          s.done,
                          style: const TextStyle(
                            color: TangleColors.mint,
                            fontWeight: FontWeight.w900,
                          ),
                        )
                      else
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const CoinIcon(size: 18),
                            const SizedBox(width: 4),
                            Text(
                              '${challenge.rewardCoins}',
                              style: const TextStyle(
                                color: TangleColors.cream,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
