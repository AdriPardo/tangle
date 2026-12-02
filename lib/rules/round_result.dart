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
    this.mode = 'endless',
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
  final String mode;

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
