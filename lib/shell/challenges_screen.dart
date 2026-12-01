import 'package:material_ui/material_ui.dart';

import 'package:tangle/progression/challenges.dart';
import 'package:tangle/shell/tangle_colors.dart';
import 'package:tangle/shell/tangle_page.dart';
import 'package:tangle/shell/tangle_scope.dart';

/// The data-driven challenge list. Playing stays on the endless route.
class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final completed =
        TangleScope.watch(context)?.progress.save.completedChallenges ??
        const <String>[];
    final Set<String> done = Set<String>.of(completed);

    return TanglePage(
      title: 'Challenges',
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: challengeCatalog.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(height: 8),
        itemBuilder: (BuildContext context, int index) {
          final ChallengeDefinition challenge = challengeCatalog[index];
          final bool complete = done.contains(challenge.id);
          return DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF243140),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          challenge.title,
                          style: const TextStyle(
                            color: TangleColors.cream,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${challenge.rewardCoins} coins',
                          style: const TextStyle(
                            color: TangleColors.mist,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (complete)
                    const Text(
                      'Done',
                      style: TextStyle(
                        color: TangleColors.coral,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
