import 'package:material_ui/material_ui.dart';

import 'package:tangle/rules/round_snapshot.dart';
import 'package:tangle/shell/tangle_colors.dart';

/// Score and remaining lives for the round that is on screen.
class PlayHud extends StatelessWidget {
  const PlayHud({required this.snapshot, super.key});

  final RoundSnapshot snapshot;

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

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Row(
        children: <Widget>[
          Text('Score', style: label),
          const SizedBox(width: 8),
          Text('${snapshot.score}', style: value),
          const Spacer(),
          Text('Lives', style: label),
          const SizedBox(width: 8),
          Text('${snapshot.lives}', style: value),
          const SizedBox(width: 10),
          _LifePips(
            lives: snapshot.lives,
            startingLives: snapshot.startingLives,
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
