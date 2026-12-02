import 'package:tangle/rules/round_event.dart';

/// Immutable view of the numbers the HUD, pause, and game-over panel read.
class RoundSnapshot {
  const RoundSnapshot({
    required this.score,
    required this.lives,
    required this.startingLives,
    required this.isGameOver,
    this.combo = 0,
    this.multiplier = 1,
    this.isPaused = false,
    this.milestonesReached = 0,
    this.eventSerial = 0,
    this.lastEvent = RoundEvent.none,
    this.lastEventMilestone = false,
    this.slowMotion = false,
    this.difficultyStep = 0,
  });

  final int score;
  final int lives;
  final int startingLives;
  final bool isGameOver;
  final int combo;
  final int multiplier;
  final bool isPaused;

  /// How many combo milestones this round has crossed. The shell uses the
  /// increase to play feedback once, without waiting on an animation.
  final int milestonesReached;
  final int eventSerial;
  final RoundEvent lastEvent;
  final bool lastEventMilestone;
  final bool slowMotion;
  final int difficultyStep;

  @override
  bool operator ==(Object other) {
    return other is RoundSnapshot &&
        other.score == score &&
        other.lives == lives &&
        other.startingLives == startingLives &&
        other.isGameOver == isGameOver &&
        other.combo == combo &&
        other.multiplier == multiplier &&
        other.isPaused == isPaused &&
        other.milestonesReached == milestonesReached &&
        other.eventSerial == eventSerial &&
        other.lastEvent == lastEvent &&
        other.lastEventMilestone == lastEventMilestone &&
        other.slowMotion == slowMotion &&
        other.difficultyStep == difficultyStep;
  }

  @override
  int get hashCode => Object.hash(
    score,
    lives,
    startingLives,
    isGameOver,
    combo,
    multiplier,
    isPaused,
    milestonesReached,
    eventSerial,
    lastEvent,
    lastEventMilestone,
    slowMotion,
    difficultyStep,
  );
}
