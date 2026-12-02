import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:tangle/progression/challenges.dart';
import 'package:tangle/progression/clock.dart';
import 'package:tangle/progression/daily_rewards.dart';
import 'package:tangle/progression/economy.dart';
import 'package:tangle/progression/levels.dart';
import 'package:tangle/progression/missions.dart';
import 'package:tangle/progression/player_save.dart';
import 'package:tangle/progression/save_store.dart';
import 'package:tangle/progression/shop.dart';
import 'package:tangle/progression/skill.dart';
import 'package:tangle/rules/adaptive_pace.dart';
import 'package:tangle/rules/round.dart';
import 'package:tangle/rules/round_result.dart';

/// Coins granted when a round first reaches game over.
class RoundSettlement {
  const RoundSettlement({
    required this.result,
    required this.roundCoins,
    required this.challengeIds,
    required this.challengeCoins,
    this.previousBest = 0,
    this.xpGained = 0,
    this.levelBefore = 1,
    this.levelAfter = 1,
    this.levelRewards = const <LevelReward>[],
    this.missionsCompleted = const <int>[],
    this.dailyRunBest = 0,
    this.previousDailyRunBest = 0,
    this.collectedCoins = 0,
  });

  final RoundResult result;
  final int roundCoins;
  final List<String> challengeIds;
  final int challengeCoins;

  /// Best score before this round.
  final int previousBest;
  final int xpGained;
  final int levelBefore;
  final int levelAfter;
  final List<LevelReward> levelRewards;

  /// Mission slots this round finished (ready to claim).
  final List<int> missionsCompleted;

  /// Daily-run bests, only set for a daily-run round.
  final int dailyRunBest;
  final int previousDailyRunBest;

  /// Coins picked up from coin objects during the round.
  final int collectedCoins;

  bool get newBest => result.score > previousBest && result.score > 0;

  bool get leveledUp => levelAfter > levelBefore;

  int get coinsAwarded =>
      roundCoins +
      challengeCoins +
      collectedCoins +
      levelRewards.fold<int>(0, (int sum, LevelReward r) => sum + r.coins);
}

/// One of today's missions with its progress.
class MissionStatus {
  const MissionStatus({
    required this.slot,
    required this.definition,
    required this.progress,
    required this.claimed,
  });

  final int slot;
  final MissionDefinition definition;
  final int progress;
  final bool claimed;

  bool get complete => progress >= definition.target;

  bool get claimable => complete && !claimed;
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
    LevelCurve? levels,
    this.skill = const SkillModel(),
  }) : save = initial ?? const PlayerSave.initial(),
       _clock = clock ?? const SystemClock(),
       economy = economy ?? const EconomyConfig(),
       daily = daily ?? const DailyRewardTrack(),
       levels = levels ?? defaultLevelCurve {
    _repository = repository;
  }

  PlayerSave save;
  SaveRepository? _repository;
  final Clock _clock;
  final EconomyConfig economy;
  final DailyRewardTrack daily;
  final LevelCurve levels;
  final SkillModel skill;

  bool _dirty = false;
  int _loadToken = 0;
  int lastRoundCoins = 0;
  int lastChallengeCoins = 0;
  Future<void> _writes = Future<void>.value();

  Clock get clock => _clock;

  bool dailyAvailable() => daily.isAvailable(save, _clock.now());

  int dailyPreview() => daily.peek(save, _clock.now());

  /// 0-based day of the seven-day calendar that today pays (or paid).
  int dailyDayIndex() => daily.dayIndex(save, _clock.now());

  String get today => localDate(_clock.now());

  int get level => levels.levelFor(save.xp);

  int get xpIntoLevel => levels.xpIntoLevel(save.xp);

  int get xpForNext => levels.xpForNext(save.xp);

  /// Today's three missions. Progress from another day reads as zero.
  List<MissionStatus> missions() {
    final String date = today;
    final List<MissionDefinition> defs = missionsFor(date);
    final bool current = save.missionsDate == date;
    return <MissionStatus>[
      for (var i = 0; i < defs.length; i++)
        MissionStatus(
          slot: i,
          definition: defs[i],
          progress: current && i < save.missionProgress.length
              ? save.missionProgress[i]
              : 0,
          claimed:
              current &&
              i < save.missionClaimed.length &&
              save.missionClaimed[i],
        ),
    ];
  }

  int get claimableMissions =>
      missions().where((MissionStatus m) => m.claimable).length;

  /// Grants a finished mission once. Returns the coins added.
  int claimMission(int slot) {
    final List<MissionStatus> list = missions();
    if (slot < 0 || slot >= list.length || !list[slot].claimable) {
      return 0;
    }
    final int coins = list[slot].definition.rewardCoins;
    final List<bool> claimed = <bool>[
      for (final MissionStatus m in list) m.claimed || m.slot == slot,
    ];
    save = save.copyWith(
      coins: save.coins + coins,
      missionsDate: today,
      missionProgress: <int>[for (final MissionStatus m in list) m.progress],
      missionClaimed: claimed,
    );
    _grantXp(missionXp);
    _persist();
    notifyListeners();
    return coins;
  }

  /// Whether today's daily run has been played.
  bool get dailyRunPlayed => save.dailyRunDate == today;

  int get dailyRunBest => dailyRunPlayed ? save.dailyRunBest : 0;

  /// Spends coins on one booster charge. False when it cannot be afforded.
  bool buyBoosterCharge(BoosterItem item) {
    final ShopResult result = buyBooster(save, item);
    if (!result.purchased) {
      return false;
    }
    save = result.save;
    _persist();
    notifyListeners();
    return true;
  }

  /// Pace of the next endless round, from the player's recent rounds.
  PaceConfig paceForNextRound() => skill.paceFor(save);

  void setAnalyticsConsent(bool granted) {
    save = save.copyWith(
      analyticsConsent: granted
          ? AnalyticsConsent.granted
          : AnalyticsConsent.denied,
    );
    _persist();
    notifyListeners();
  }

  void setHaptics(bool on) {
    save = save.copyWith(hapticsOn: on);
    _persist();
    notifyListeners();
  }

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

  /// Best score before the round now running started. The HUD raises
  /// [PlayerSave.bestScore] live, so the result screen reads this one.
  int bestBeforeRound = 0;

  /// Call when a round starts, so the result screen can compare.
  void noteRoundStart() {
    bestBeforeRound = save.bestScore;
  }

  /// Records a finished round: games, points, coins, best, challenges,
  /// experience and level rewards, daily missions, and the daily run.
  RoundSettlement finish(Round round, {String mode = 'endless'}) {
    final RoundResult result = round.toResult(mode: mode);
    final int previousBest = bestBeforeRound;
    final bool daily = mode == 'daily';
    final int games = save.totalGames + 1;
    final int roundCoins = economy.coinsForRound(result.score);
    final int best = !daily && result.score > save.bestScore
        ? result.score
        : save.bestScore;
    save = save.copyWith(
      totalGames: games,
      totalPoints: save.totalPoints + result.score,
      coins: save.coins + roundCoins + result.coinsCollected,
      bestScore: best,
      bestCombo: result.bestCombo > save.bestCombo
          ? result.bestCombo
          : save.bestCombo,
    );
    save = skill.update(save, result);
    final int coinsBeforeChallenges = save.coins;
    final List<String> ids = _grantChallenges(result, totalGames: games);
    final int challengeCoins = save.coins - coinsBeforeChallenges;

    final List<int> missionsDone = _advanceMissions(result);

    var previousDaily = 0;
    var dailyBest = 0;
    if (daily) {
      previousDaily = dailyRunBest;
      dailyBest = result.score > previousDaily ? result.score : previousDaily;
      save = save.copyWith(dailyRunDate: today, dailyRunBest: dailyBest);
    }

    final int levelBefore = level;
    final int xp = levels.xpForRound(result);
    final List<LevelReward> rewards = _grantXp(xp);

    lastRoundCoins = roundCoins;
    lastChallengeCoins = challengeCoins;
    _persist();
    notifyListeners();
    return RoundSettlement(
      result: result,
      roundCoins: roundCoins,
      challengeIds: ids,
      challengeCoins: challengeCoins,
      previousBest: daily ? previousDaily : previousBest,
      xpGained: xp,
      levelBefore: levelBefore,
      levelAfter: level,
      levelRewards: rewards,
      missionsCompleted: missionsDone,
      dailyRunBest: dailyBest,
      previousDailyRunBest: previousDaily,
      collectedCoins: result.coinsCollected,
    );
  }

  /// The closest unfinished challenge and how far this result got, or null.
  ({String id, double progress})? nearestChallenge(RoundResult result) {
    final Set<String> done = Set<String>.of(save.completedChallenges);
    ({String id, double progress})? best;
    for (final ChallengeDefinition challenge in challengeCatalog) {
      if (done.contains(challenge.id)) {
        continue;
      }
      final double value = switch (challenge.kind) {
        ChallengeKind.score => result.score.toDouble(),
        ChallengeKind.combo => result.bestCombo.toDouble(),
        ChallengeKind.cleanSorts => result.bestCleanStreak.toDouble(),
        ChallengeKind.objectsSorted => result.objectsSorted.toDouble(),
        ChallengeKind.gamesPlayed => save.totalGames.toDouble(),
        ChallengeKind.perfectSorts => result.perfectSorts.toDouble(),
        ChallengeKind.bombsDodged => result.bombsDodged.toDouble(),
        ChallengeKind.fevers => result.feversReached.toDouble(),
        ChallengeKind.surviveSeconds => result.durationSeconds,
        ChallengeKind.scoreWithin || ChallengeKind.scoreWithMistakes => -1,
      };
      if (value < 0) {
        continue;
      }
      final double progress = (value / challenge.target).clamp(0.0, 0.99);
      if (best == null || progress > best.progress) {
        best = (id: challenge.id, progress: progress);
      }
    }
    return best;
  }

  List<int> _advanceMissions(RoundResult result) {
    final List<MissionStatus> before = missions();
    final List<int> progress = <int>[
      for (final MissionStatus m in before)
        m.claimed ? m.progress : m.definition.advance(m.progress, result),
    ];
    final List<int> finished = <int>[
      for (final MissionStatus m in before)
        if (!m.complete && progress[m.slot] >= m.definition.target) m.slot,
    ];
    save = save.copyWith(
      missionsDate: today,
      missionProgress: progress,
      missionClaimed: <bool>[for (final MissionStatus m in before) m.claimed],
    );
    return finished;
  }

  /// Adds experience and grants every level reward crossed on the way.
  List<LevelReward> _grantXp(int amount) {
    if (amount <= 0) {
      return const <LevelReward>[];
    }
    save = save.copyWith(xp: save.xp + amount);
    final int reached = level;
    final List<LevelReward> rewards = <LevelReward>[];
    var claimed = save.levelRewardsClaimed;
    while (claimed < reached) {
      claimed += 1;
      final LevelReward reward = rewardForLevel(claimed);
      rewards.add(reward);
      save = save.copyWith(
        coins: save.coins + reward.coins,
        secondChanceCharges: save.secondChanceCharges + reward.secondChance,
        slowMotionCharges: save.slowMotionCharges + reward.slowMotion,
        unlockedCosmetics: <String>[
          ...save.unlockedCosmetics,
          for (final String id in reward.cosmetics)
            if (!save.unlockedCosmetics.contains(id)) id,
        ],
        levelRewardsClaimed: claimed,
      );
    }
    return rewards;
  }

  /// True when the latest [claimDaily] also added boosters.
  bool lastDailyGaveBoosters = false;

  int claimDaily() {
    final DailyClaim claim = daily.claim(save, _clock.now());
    if (claim.coins <= 0) {
      return 0;
    }
    lastDailyGaveBoosters = claim.boosters;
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
