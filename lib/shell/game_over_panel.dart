import 'package:material_ui/material_ui.dart';

import 'package:tangle/shell/tangle_colors.dart';
import 'package:tangle/shell/tangle_primary_button.dart';

/// Score, best, coins, and the next action. This is the results surface.
class GameOverPanel extends StatelessWidget {
  const GameOverPanel({
    required this.score,
    required this.bestScore,
    required this.coinsEarned,
    required this.onPlayAgain,
    required this.onMenu,
    this.onContinue,
    this.onDoubleCoins,
    super.key,
  });

  final int score;
  final int bestScore;
  final int coinsEarned;
  final VoidCallback onPlayAgain;
  final VoidCallback onMenu;
  final VoidCallback? onContinue;
  final VoidCallback? onDoubleCoins;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final double titleSize = (width * 0.09).clamp(32.0, 44.0);
    final double scoreSize = (width * 0.16).clamp(48.0, 72.0);
    final double horizontal = width < 360 ? 20.0 : 32.0;
    final TextStyle mist = TextStyle(
      color: TangleColors.mist,
      fontSize: width < 360 ? 14 : 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.4,
    );

    return Material(
      color: const Color(0xF21B2430),
      child: Padding(
        padding: EdgeInsets.fromLTRB(horizontal, 24, horizontal, 28),
        child: Column(
          children: <Widget>[
            const Spacer(flex: 3),
            Text(
              'Game over',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: TangleColors.cream,
                fontSize: titleSize,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
            const SizedBox(height: 20),
            Text('Score', textAlign: TextAlign.center, style: mist),
            const SizedBox(height: 6),
            Text(
              '$score',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: TangleColors.cream,
                fontSize: scoreSize,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
            const SizedBox(height: 16),
            Text('Best $bestScore', textAlign: TextAlign.center, style: mist),
            const SizedBox(height: 6),
            Text(
              'Coins +$coinsEarned',
              textAlign: TextAlign.center,
              style: mist,
            ),
            const Spacer(flex: 4),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (onContinue != null) ...<Widget>[
                      TangleSecondaryButton(
                        label: 'Continue',
                        onPressed: onContinue!,
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (onDoubleCoins != null) ...<Widget>[
                      TangleSecondaryButton(
                        label: 'Double coins',
                        onPressed: onDoubleCoins!,
                      ),
                      const SizedBox(height: 12),
                    ],
                    TanglePrimaryButton(
                      label: 'Play again',
                      onPressed: onPlayAgain,
                    ),
                    const SizedBox(height: 12),
                    TangleSecondaryButton(label: 'Menu', onPressed: onMenu),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
