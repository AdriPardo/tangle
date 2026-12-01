import 'package:material_ui/material_ui.dart';

import 'package:tangle/rules/round_snapshot.dart';
import 'package:tangle/shell/tangle_colors.dart';

/// A small HUD action such as pause or a booster.
class HudAction {
  const HudAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;
}

/// Score, best, lives, combo, and the pause control.
class PlayHud extends StatelessWidget {
  const PlayHud({
    required this.snapshot,
    required this.bestScore,
    this.onPause,
    this.actions = const <HudAction>[],
    super.key,
  });

  final RoundSnapshot snapshot;
  final int bestScore;
  final VoidCallback? onPause;
  final List<HudAction> actions;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final double valueSize = width < 360 ? 22 : 28;
    final double labelSize = width < 360 ? 13 : 14;
    final TextStyle label = TextStyle(
      color: TangleColors.mist,
      fontSize: labelSize,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.4,
    );
    final TextStyle value = TextStyle(
      color: TangleColors.cream,
      fontSize: valueSize,
      fontWeight: FontWeight.w800,
      height: 1,
    );
    final TextStyle comboStyle = TextStyle(
      color: TangleColors.coral,
      fontSize: labelSize + 2,
      fontWeight: FontWeight.w800,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text('Score', style: label),
              const SizedBox(width: 8),
              Text('${snapshot.score}', style: value),
              const SizedBox(width: 16),
              Text('Best $bestScore', style: label),
              const Spacer(),
              if (onPause != null)
                TextButton(onPressed: onPause, child: const Text('Pause')),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: <Widget>[
              Text('Lives', style: label),
              const SizedBox(width: 8),
              Text('${snapshot.lives}', style: value),
              const SizedBox(width: 10),
              _LifePips(
                lives: snapshot.lives,
                startingLives: snapshot.startingLives,
              ),
              const Spacer(),
              if (snapshot.combo > 1) ...<Widget>[
                Text('Combo ${snapshot.combo}', style: comboStyle),
                if (snapshot.multiplier > 1) ...<Widget>[
                  const SizedBox(width: 8),
                  Text('x${snapshot.multiplier}', style: comboStyle),
                ],
              ],
            ],
          ),
          if (actions.isNotEmpty)
            Row(
              children: <Widget>[
                for (final HudAction action in actions)
                  TextButton(
                    onPressed: action.onPressed,
                    child: Text(action.label),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _LifePips extends StatelessWidget {
  const _LifePips({required this.lives, required this.startingLives});

  final int lives;
  final int startingLives;

  @override
  Widget build(BuildContext context) {
    final int total = startingLives < 1 ? 1 : startingLives;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 0; i < total; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 6),
          _LifePip(filled: i < lives),
        ],
      ],
    );
  }
}

class _LifePip extends StatelessWidget {
  const _LifePip({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: filled ? TangleColors.coral : const Color(0x00000000),
        shape: BoxShape.circle,
        border: Border.all(
          color: filled ? TangleColors.coral : TangleColors.mist,
          width: 2,
        ),
      ),
    );
  }
}
