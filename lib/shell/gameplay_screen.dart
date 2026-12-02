import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tangle/core/release_flags.dart';
import 'package:tangle/game/presentation.dart';
import 'package:tangle/game/tangle_playfield.dart';
import 'package:tangle/progression/boosters.dart';
import 'package:tangle/progression/player_progress.dart';
import 'package:tangle/progression/player_save.dart';
import 'package:tangle/rules/round_event.dart';
import 'package:tangle/rules/round_snapshot.dart';
import 'package:tangle/services/analytics.dart';
import 'package:tangle/services/audio.dart';
import 'package:tangle/services/tangle_services.dart';
import 'package:tangle/shell/game_over_panel.dart';
import 'package:tangle/shell/pause_panel.dart';
import 'package:tangle/shell/play_hud.dart';
import 'package:tangle/shell/tangle_colors.dart';
import 'package:tangle/shell/tangle_primary_button.dart';
import 'package:tangle/shell/tangle_scope.dart';

/// The play route: HUD, belt, pause, hint, and results on the same route.
class GameplayScreen extends StatefulWidget {
  const GameplayScreen({super.key});

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> {
  TanglePlayfield? _game;
  TangleServices? _services;
  bool _bound = false;
  bool _settled = false;
  int _seenEvent = 0;
  int _seenMilestones = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final TangleServices? services = TangleScope.maybeOf(context);
    _services = services;
    if (_bound || services == null) {
      return;
    }
    _bound = true;
    final PlayerSave save = services.progress.save;
    final TanglePlayfield game = TanglePlayfield(
      presentation: resolvePresentation(
        themeId: save.selectedTheme,
        objectSkinId: save.selectedObjectSkin,
        containerId: save.selectedContainer,
        backgroundId: save.selectedBackground,
      ),
    );
    game.hud.addListener(_onHud);
    _game = game;
    services.noteRoundStarted();
  }

  @override
  void dispose() {
    final TanglePlayfield? game = _game;
    if (game != null) {
      game.hud.removeListener(_onHud);
      game.hud.dispose();
    }
    super.dispose();
  }

  void _onHud() {
    if (!mounted) {
      return;
    }
    final TangleServices? services = _services;
    final TanglePlayfield? game = _game;
    if (services == null || game == null) {
      return;
    }
    final RoundSnapshot snapshot = game.hud.value;
    final PlayerProgress progress = services.progress;
    if (snapshot.score > progress.save.bestScore) {
      progress.noteScore(snapshot.score);
    }
    final List<String> completed = progress.observe(game.round);
    for (final String id in completed) {
      services.analytics.track(
        AnalyticsEvent(
          name: AnalyticsEvent.challengeCompleted,
          rewardType: id,
          score: snapshot.score,
          mode: 'endless',
        ),
      );
      services.audio.play(AudioCue.reward);
    }
    if (snapshot.eventSerial != _seenEvent) {
      _seenEvent = snapshot.eventSerial;
      _playEvent(services, snapshot);
    }
    if (snapshot.milestonesReached > _seenMilestones) {
      _seenMilestones = snapshot.milestonesReached;
      services.analytics.track(
        AnalyticsEvent(
          name: AnalyticsEvent.comboReached,
          score: snapshot.score,
          mode: 'endless',
        ),
      );
    }
    if (snapshot.isGameOver && !_settled) {
      _settled = true;
      final RoundSettlement settlement = progress.finish(game.round);
      services.noteRoundFinished(settlement);
    }
  }

  void _playEvent(TangleServices services, RoundSnapshot snapshot) {
    final AudioCue? cue = switch (snapshot.lastEvent) {
      RoundEvent.gameOver => AudioCue.gameOver,
      RoundEvent.correct when snapshot.lastEventMilestone => AudioCue.combo,
      RoundEvent.correct => AudioCue.correct,
      RoundEvent.wrong || RoundEvent.miss => AudioCue.wrong,
      RoundEvent.none => null,
    };
    if (cue != null) {
      services.audio.play(cue);
    }
  }

  void _playAgain() {
    final TanglePlayfield? game = _game;
    final TangleServices? services = _services;
    if (game == null || services == null) {
      return;
    }
    _settled = false;
    _seenEvent = 0;
    _seenMilestones = 0;
    game.restart();
    services.noteRoundStarted();
  }

  void _use(Booster booster) {
    final TanglePlayfield? game = _game;
    final TangleServices? services = _services;
    if (game == null || services == null) {
      return;
    }
    final PlayerSave? next = booster.use(game.round, services.progress.save);
    if (next == null) {
      return;
    }
    services.progress.replaceSave(next);
    game.syncHud();
    services.audio.play(AudioCue.reward);
  }

  Future<void> _continue() async {
    final TanglePlayfield? game = _game;
    final TangleServices? services = _services;
    if (game == null || services == null) {
      return;
    }
    final bool restored = await services.rewards.continueRound(
      gateway: services.ads,
      analytics: services.analytics,
      round: game.round,
      optedIn: true,
    );
    if (!restored || !mounted) {
      return;
    }
    game.syncHud();
  }

  Future<void> _doubleCoins() async {
    final TangleServices? services = _services;
    if (services == null) {
      return;
    }
    await services.rewards.doubleCoins(
      gateway: services.ads,
      analytics: services.analytics,
      progress: services.progress,
      coinsEarned: services.progress.lastRoundCoins,
      optedIn: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final TanglePlayfield? game = _game;
    final TangleServices? services = TangleScope.watch(context) ?? _services;
    if (game == null || services == null) {
      return const ColoredBox(color: TangleColors.ink);
    }
    final double width = MediaQuery.sizeOf(context).width;
    final double horizontal = width < 360 ? 20.0 : 32.0;
    final PlayerSave save = services.progress.save;
    final bool rewarded =
        ReleaseFlags.realMoneyAndAds && services.ads.offersRewardedPlacements;

    return Scaffold(
      backgroundColor: TangleColors.ink,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            Column(
              children: <Widget>[
                ValueListenableBuilder<RoundSnapshot>(
                  valueListenable: game.hud,
                  builder: (BuildContext context, RoundSnapshot snapshot, _) {
                    return PlayHud(
                      snapshot: snapshot,
                      bestScore: save.bestScore,
                      onPause: snapshot.isGameOver || snapshot.isPaused
                          ? null
                          : () {
                              services.audio.play(AudioCue.button);
                              game.pauseRound();
                            },
                      actions: <HudAction>[
                        for (final Booster booster in boosterCatalog)
                          if (booster.canUse(game.round, save))
                            HudAction(
                              label: booster.label,
                              onPressed: () => _use(booster),
                            ),
                      ],
                    );
                  },
                ),
                if (!save.hintSeen)
                  _HintBanner(onDismiss: services.progress.markHintSeen),
                Expanded(
                  child: GameWidget<TanglePlayfield>(
                    game: game,
                    autofocus: false,
                  ),
                ),
                ValueListenableBuilder<RoundSnapshot>(
                  valueListenable: game.hud,
                  builder: (BuildContext context, RoundSnapshot snapshot, _) {
                    return Visibility(
                      visible: !snapshot.isGameOver && !snapshot.isPaused,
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
              valueListenable: game.hud,
              builder: (BuildContext context, RoundSnapshot snapshot, _) {
                if (snapshot.isPaused) {
                  return PausePanel(
                    onResume: () {
                      game.resumeRound();
                    },
                    onMenu: () {
                      Navigator.of(context).pop();
                    },
                  );
                }
                if (!snapshot.isGameOver) {
                  return const SizedBox.shrink();
                }
                final int coins =
                    services.progress.lastRoundCoins +
                    services.progress.lastChallengeCoins;
                return GameOverPanel(
                  score: snapshot.score,
                  bestScore: save.bestScore,
                  coinsEarned: coins,
                  onPlayAgain: _playAgain,
                  onMenu: () {
                    Navigator.of(context).pop();
                  },
                  onContinue: rewarded ? () => _continue() : null,
                  onDoubleCoins: rewarded ? () => _doubleCoins() : null,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HintBanner extends StatelessWidget {
  const _HintBanner({required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
      child: Row(
        children: <Widget>[
          const Expanded(
            child: Text(
              'Tap the color that matches the front object.',
              style: TextStyle(
                color: TangleColors.cream,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(onPressed: onDismiss, child: const Text('Got it')),
        ],
      ),
    );
  }
}
