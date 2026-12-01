/// Immutable view of the numbers the HUD and the game-over screen read.
class RoundSnapshot {
  const RoundSnapshot({
    required this.score,
    required this.lives,
    required this.startingLives,
    required this.isGameOver,
  });

  final int score;
  final int lives;
  final int startingLives;
  final bool isGameOver;

  @override
  bool operator ==(Object other) {
    return other is RoundSnapshot &&
        other.score == score &&
        other.lives == lives &&
        other.startingLives == startingLives &&
        other.isGameOver == isGameOver;
  }

  @override
  int get hashCode => Object.hash(score, lives, startingLives, isGameOver);
}
