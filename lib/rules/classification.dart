/// What a container press did to the lead object.
enum ClassificationVerdict {
  /// The lead object matched the container.
  correct,

  /// The lead object did not match. It still leaves the belt.
  wrong,

  /// No lead object, or the round is already over.
  ignored,
}

/// Outcome of one classification attempt.
class ClassificationResult {
  const ClassificationResult({
    required this.verdict,
    required this.pointsAwarded,
    required this.score,
    required this.lives,
    required this.roundEnded,
    this.combo = 0,
    this.multiplier = 1,
    this.milestone = false,
  });

  const ClassificationResult.ignored({
    required this.score,
    required this.lives,
    required this.roundEnded,
  }) : verdict = ClassificationVerdict.ignored,
       pointsAwarded = 0,
       combo = 0,
       multiplier = 1,
       milestone = false;

  final ClassificationVerdict verdict;
  final int pointsAwarded;
  final int score;
  final int lives;
  final bool roundEnded;
  final int combo;
  final int multiplier;

  /// True when this correct sort landed on a configured combo milestone.
  final bool milestone;
}
