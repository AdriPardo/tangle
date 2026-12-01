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
  });

  const ClassificationResult.ignored({
    required this.score,
    required this.lives,
    required this.roundEnded,
  }) : verdict = ClassificationVerdict.ignored,
       pointsAwarded = 0;

  final ClassificationVerdict verdict;
  final int pointsAwarded;
  final int score;
  final int lives;
  final bool roundEnded;
}
