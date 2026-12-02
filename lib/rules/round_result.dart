/// Score the first time it reached a value, in playing seconds.
class ScoreMark {
  const ScoreMark({required this.score, required this.elapsedSeconds});

  final int score;
  final double elapsedSeconds;
}

/// Facts a challenge evaluator can read. It does not see widgets or Flame.
class RoundResult {
  const RoundResult({
    required this.score,
    required this.bestCombo,
    required this.bestCleanStreak,
    required this.mistakes,
    required this.objectsSorted,
    required this.durationSeconds,
    required this.difficultyStep,
    required this.scoreMarks,
    required this.gameOver,
    this.perfectSorts = 0,
    this.bombsDodged = 0,
    this.coinsCollected = 0,
    this.feversReached = 0,
    this.sortedByColor = const <int>[],
    this.mode = 'endless',
    this.difficultyClock,
    this.averagePace = 1,
  });

  final int score;
  final int bestCombo;
  final int bestCleanStreak;
  final int mistakes;
  final int objectsSorted;
  final double durationSeconds;
  final int difficultyStep;
  final List<ScoreMark> scoreMarks;
  final bool gameOver;
  final int perfectSorts;
  final int bombsDodged;
  final int coinsCollected;
  final int feversReached;

  /// Correct sorts per color, indexed by `ObjectColor.index`.
  final List<int> sortedByColor;
  final String mode;

  /// Seconds of difficulty schedule reached. Null in results built by hand,
  /// where [durationSeconds] stands in.
  final double? difficultyClock;

  /// Average speed of the schedule over the round (1 is real time).
  final double averagePace;

  double get reachedClock => difficultyClock ?? durationSeconds;

  /// True when [target] was reached while the playing clock was still within
  /// [seconds]. Later time on the same round does not erase the mark.
  bool reachedScoreWithin(int target, double seconds) {
    for (final ScoreMark mark in scoreMarks) {
      if (mark.score >= target && mark.elapsedSeconds <= seconds) {
        return true;
      }
    }
    return false;
  }
}
