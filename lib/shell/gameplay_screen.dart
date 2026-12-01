import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tangle/game/gameplay_placeholder_game.dart';
import 'package:tangle/shell/tangle_colors.dart';
import 'package:tangle/shell/tangle_primary_button.dart';

/// Flame playfield plus the Flutter control that leaves it.
class GameplayScreen extends StatelessWidget {
  const GameplayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final double horizontal = width < 360 ? 20.0 : 32.0;

    return Scaffold(
      backgroundColor: TangleColors.ink,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const Expanded(
              child: GameWidget<GameplayPlaceholderGame>.controlled(
                gameFactory: GameplayPlaceholderGame.new,
                autofocus: false,
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: TanglePrimaryButton(
                    label: 'Menu',
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
