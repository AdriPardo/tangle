import 'package:tangle/progression/clock.dart';
import 'package:tangle/progression/player_save.dart';

/// One optional claim per local calendar day, walking a configurable sequence.
///
/// Skipping a day does not reset the sequence and never blocks play.
class DailyRewardTrack {
  const DailyRewardTrack({
    this.coins = const <int>[10, 15, 20, 25, 30, 40, 50, 75],
  });

  final List<int> coins;

  bool isAvailable(PlayerSave save, DateTime now) {
    if (coins.isEmpty) {
      return false;
    }
    return save.lastDailyRewardDate != localDate(now);
  }

  int peek(PlayerSave save) {
    if (coins.isEmpty) {
      return 0;
    }
    return coins[save.dailyRewardIndex % coins.length];
  }

  /// Grants today's reward. Returns the coins added, or 0 when already claimed
  /// or the sequence is empty.
  DailyClaim claim(PlayerSave save, DateTime now) {
    if (!isAvailable(save, now)) {
      return DailyClaim(save, 0);
    }
    final int reward = peek(save);
    return DailyClaim(
      save.copyWith(
        coins: save.coins + reward,
        dailyRewardIndex: save.dailyRewardIndex + 1,
        lastDailyRewardDate: localDate(now),
      ),
      reward,
    );
  }

  /// An extra reward from a completed rewarded placement.
  ///
  /// It advances the sequence and does not consume today's optional claim.
  DailyClaim claimExtra(PlayerSave save) {
    if (coins.isEmpty) {
      return DailyClaim(save, 0);
    }
    final int reward = peek(save);
    return DailyClaim(
      save.copyWith(
        coins: save.coins + reward,
        dailyRewardIndex: save.dailyRewardIndex + 1,
      ),
      reward,
    );
  }
}

class DailyClaim {
  const DailyClaim(this.save, this.coins);

  final PlayerSave save;
  final int coins;
}
