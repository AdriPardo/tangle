import 'package:material_ui/material_ui.dart';

import 'package:tangle/shell/tangle_colors.dart';
import 'package:tangle/shell/tangle_primary_button.dart';

/// Final score plus play again and the return to the menu.
class GameOverPanel extends StatelessWidget {
  const GameOverPanel({
    required this.score,
    required this.onPlayAgain,
    required this.onMenu,
    super.key,
  });

  final int score;
  final VoidCallback onPlayAgain;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final double titleSize = (width * 0.09).clamp(32.0, 44.0);
    final double scoreSize = (width * 0.16).clamp(48.0, 72.0);
    final double horizontal = width < 360 ? 20.0 : 32.0;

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
            Text(
              'Score',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: TangleColors.mist,
                fontSize: width < 360 ? 14 : 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
              ),
            ),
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
            const Spacer(flex: 4),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    TanglePrimaryButton(
                      label: 'Play again',
                      onPressed: onPlayAgain,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: onMenu,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: TangleColors.cream,
                        side: const BorderSide(
                          color: TangleColors.mist,
                          width: 1.5,
                        ),
                        minimumSize: const Size.fromHeight(56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                      child: const Text('Menu'),
                    ),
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
