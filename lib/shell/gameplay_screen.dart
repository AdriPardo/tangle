import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tangle/game/tangle_playfield.dart';
import 'package:tangle/rules/round_snapshot.dart';
import 'package:tangle/shell/game_over_panel.dart';
import 'package:tangle/shell/play_hud.dart';
import 'package:tangle/shell/tangle_colors.dart';
import 'package:tangle/shell/tangle_primary_button.dart';

/// The play route: HUD, the Flame belt, and game over on the same route.
class GameplayScreen extends StatefulWidget {
  const GameplayScreen({super.key});

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> {
  late final TanglePlayfield _game = TanglePlayfield();

  @override
  void dispose() {
    _game.hud.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final double horizontal = width < 360 ? 20.0 : 32.0;

    return Scaffold(
      backgroundColor: TangleColors.ink,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            Column(
              children: <Widget>[
                ValueListenableBuilder<RoundSnapshot>(
                  valueListenable: _game.hud,
                  builder: (BuildContext context, RoundSnapshot snapshot, _) {
                    return PlayHud(snapshot: snapshot);
                  },
                ),
                Expanded(
                  child: GameWidget<TanglePlayfield>(
                    game: _game,
                    autofocus: false,
                  ),
                ),
                ValueListenableBuilder<RoundSnapshot>(
                  valueListenable: _game.hud,
                  builder: (BuildContext context, RoundSnapshot snapshot, _) {
                    return Visibility(
                      visible: !snapshot.isGameOver,
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontal,
                          8,
                          horizontal,
                          20,
                        ),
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
                    );
                  },
                ),
              ],
            ),
            ValueListenableBuilder<RoundSnapshot>(
              valueListenable: _game.hud,
              builder: (BuildContext context, RoundSnapshot snapshot, _) {
                if (!snapshot.isGameOver) {
                  return const SizedBox.shrink();
                }
                return GameOverPanel(
                  score: snapshot.score,
                  onPlayAgain: _game.restart,
                  onMenu: () {
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
