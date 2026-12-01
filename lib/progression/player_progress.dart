import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:tangle/progression/challenges.dart';
import 'package:tangle/progression/clock.dart';
import 'package:tangle/progression/daily_rewards.dart';
import 'package:tangle/progression/economy.dart';
import 'package:tangle/progression/player_save.dart';
import 'package:tangle/progression/save_store.dart';
import 'package:tangle/rules/round.dart';
import 'package:tangle/rules/round_result.dart';

/// Coins granted when a round first reaches game over.
class RoundSettlement {
  const RoundSettlement({
    required this.result,
    required this.roundCoins,
    required this.challengeIds,
    required this.challengeCoins,
  });

  final RoundResult result;
  final int roundCoins;
  final List<String> challengeIds;
  final int challengeCoins;

  int get coinsAwarded => roundCoins + challengeCoins;
}

/// The saved profile and the mutations the shell is allowed to make.
///
/// This is not a game manager. It does not tick the belt or decide a sort.
class PlayerProgress extends ChangeNotifier {
  PlayerProgress({
    PlayerSave? initial,
    SaveRepository? repository,
    Clock? clock,
    EconomyConfig? economy,
    DailyRewardTrack? daily,
  }) : save = initial ?? const PlayerSave.initial(),
       _clock = clock ?? const SystemClock(),
       economy = economy ?? const EconomyConfig(),
       daily = daily ?? const DailyRewardTrack() {
    _repository = repository;
  }

  PlayerSave save;
  SaveRepository? _repository;
  final Clock _clock;
  final EconomyConfig economy;
  final DailyRewardTrack daily;

  bool _dirty = false;
  int _loadToken = 0;
  int lastRoundCoins = 0;
  int lastChallengeCoins = 0;
  Future<void> _writes = Future<void>.value();

  Clock get clock => _clock;

  bool dailyAvailable() => daily.isAvailable(save, _clock.now());

  int dailyPreview() => daily.peek(save);

  /// Points later writes at [repository] and loads when this session is still
  /// the untouched defaults. A round that already changed the profile wins.
  void attachRepository(SaveRepository repository) {
    _repository = repository;
    if (_dirty) {
      _persist();
      return;
    }
    unawaited(load());
  }

  Future<void> load() async {
    final SaveRepository? repository = _repository;
    if (repository == null) {
      return;
    }
    final int token = ++_loadToken;
    try {
      final PlayerSave loaded = await repository.load();
      if (token != _loadToken || _dirty) {
        return;
      }
      save = loaded;
      notifyListeners();
    } on Object {
      // A failed read keeps the defaults already in memory.
    }
  }

  /// Raises the stored best when [score] beats it. Returns true on a new best.
  bool noteScore(int score) {
    if (score <= save.bestScore) {
      return false;
    }
    save = save.copyWith(bestScore: score);
    _persist();
    notifyListeners();
    return true;
  }

  /// Grants challenges the current result already satisfies.
  ///
  /// [totalGames] does not include a round that has not been finished yet.
  List<String> observe(Round round) {
    return _grantChallenges(round.toResult(), totalGames: save.totalGames);
  }

  /// Records a finished round: games, points, round coins, best, challenges.
  RoundSettlement finish(Round round) {
    final RoundResult result = round.toResult();
    final int games = save.totalGames + 1;
    final int roundCoins = economy.coinsForRound(result.score);
    final int best = result.score > save.bestScore
        ? result.score
        : save.bestScore;
    save = save.copyWith(
      totalGames: games,
      totalPoints: save.totalPoints + result.score,
      coins: save.coins + roundCoins,
      bestScore: best,
    );
    final int coinsBeforeChallenges = save.coins;
    final List<String> ids = _grantChallenges(result, totalGames: games);
    final int challengeCoins = save.coins - coinsBeforeChallenges;
    lastRoundCoins = roundCoins;
    lastChallengeCoins = challengeCoins;
    _persist();
    notifyListeners();
    return RoundSettlement(
      result: result,
      roundCoins: roundCoins,
      challengeIds: ids,
      challengeCoins: challengeCoins,
    );
  }

  int claimDaily() {
    final DailyClaim claim = daily.claim(save, _clock.now());
    if (claim.coins <= 0) {
      return 0;
    }
    save = claim.save;
    _persist();
    notifyListeners();
    return claim.coins;
  }

  int claimExtraDaily() {
    final DailyClaim claim = daily.claimExtra(save);
    if (claim.coins <= 0) {
      return 0;
    }
    save = claim.save;
    _persist();
    notifyListeners();
    return claim.coins;
  }

  void addCoins(int amount) {
    if (amount <= 0) {
      return;
    }
    save = save.copyWith(coins: save.coins + amount);
    _persist();
    notifyListeners();
  }

  void replaceSave(PlayerSave next) {
    save = next;
    _persist();
    notifyListeners();
  }

  void setMusicVolume(double value) {
    save = save.copyWith(musicVolume: value.clamp(0, 1).toDouble());
    _persist();
    notifyListeners();
  }

  void setEffectsVolume(double value) {
    save = save.copyWith(effectsVolume: value.clamp(0, 1).toDouble());
    _persist();
    notifyListeners();
  }

  void markHintSeen() {
    if (save.hintSeen) {
      return;
    }
    save = save.copyWith(hintSeen: true);
    _persist();
    notifyListeners();
  }

  List<String> _grantChallenges(RoundResult result, {required int totalGames}) {
    final List<String> fresh = newlyCompletedChallenges(
      result: result,
      totalGames: totalGames,
      already: save.completedChallenges,
    );
    if (fresh.isEmpty) {
      return fresh;
    }
    var coins = save.coins;
    for (final String id in fresh) {
      coins += challengeById(id)?.rewardCoins ?? 0;
    }
    save = save.copyWith(
      coins: coins,
      completedChallenges: <String>[...save.completedChallenges, ...fresh],
    );
    _persist();
    notifyListeners();
    return fresh;
  }

  void _persist() {
    _dirty = true;
    final SaveRepository? repository = _repository;
    if (repository == null) {
      return;
    }
    final PlayerSave snapshot = save;
    _writes = _writes.then((_) async {
      try {
        await repository.save(snapshot);
      } on Object {
        // The next mutation writes again. A failed write must not stall the chain.
      }
    });
  }
}
