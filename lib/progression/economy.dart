/// Coins earned from a finished round. Challenges pay their own amounts.
///
/// Coins never change belt speed, points, or lives.
class EconomyConfig {
  const EconomyConfig({this.finishedRoundCoins = 5, this.pointsPerCoin = 20});

  final int finishedRoundCoins;

  /// Extra coins equal `score ~/ pointsPerCoin`. Zero disables the extra.
  final int pointsPerCoin;

  int coinsForRound(int score) {
    final int safeScore = score < 0 ? 0 : score;
    final int extra = pointsPerCoin <= 0 ? 0 : safeScore ~/ pointsPerCoin;
    return finishedRoundCoins + extra;
  }
}
