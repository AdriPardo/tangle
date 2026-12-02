import 'package:tangle/rules/round_result.dart';

/// What a challenge compares against a [RoundResult].
///
/// One evaluator handles every entry. New goals are new rows, not new classes.
enum ChallengeKind {
  score,
  combo,
  cleanSorts,
  objectsSorted,
  scoreWithin,
  scoreWithMistakes,
  gamesPlayed,
  perfectSorts,
  bombsDodged,
  fevers,
  surviveSeconds,
}

class ChallengeDefinition {
  const ChallengeDefinition({
    required this.id,
    required this.title,
    required this.kind,
    required this.target,
    required this.rewardCoins,
    this.withinSeconds,
    this.maxMistakes,
  });

  final String id;
  final String title;
  final ChallengeKind kind;
  final int target;
  final int rewardCoins;
  final double? withinSeconds;
  final int? maxMistakes;
}

/// About thirty goals. Endless play feeds the same result object.
const List<ChallengeDefinition> challengeCatalog = <ChallengeDefinition>[
  ChallengeDefinition(
    id: 'score.50',
    title: 'Reach 50 points',
    kind: ChallengeKind.score,
    target: 50,
    rewardCoins: 5,
  ),
  ChallengeDefinition(
    id: 'score.100',
    title: 'Reach 100 points',
    kind: ChallengeKind.score,
    target: 100,
    rewardCoins: 8,
  ),
  ChallengeDefinition(
    id: 'score.200',
    title: 'Reach 200 points',
    kind: ChallengeKind.score,
    target: 200,
    rewardCoins: 10,
  ),
  ChallengeDefinition(
    id: 'score.350',
    title: 'Reach 350 points',
    kind: ChallengeKind.score,
    target: 350,
    rewardCoins: 12,
  ),
  ChallengeDefinition(
    id: 'score.500',
    title: 'Reach 500 points',
    kind: ChallengeKind.score,
    target: 500,
    rewardCoins: 15,
  ),
  ChallengeDefinition(
    id: 'score.750',
    title: 'Reach 750 points',
    kind: ChallengeKind.score,
    target: 750,
    rewardCoins: 18,
  ),
  ChallengeDefinition(
    id: 'score.1000',
    title: 'Reach 1000 points',
    kind: ChallengeKind.score,
    target: 1000,
    rewardCoins: 25,
  ),
  ChallengeDefinition(
    id: 'score.1500',
    title: 'Reach 1500 points',
    kind: ChallengeKind.score,
    target: 1500,
    rewardCoins: 30,
  ),
  ChallengeDefinition(
    id: 'score.2500',
    title: 'Reach 2500 points',
    kind: ChallengeKind.score,
    target: 2500,
    rewardCoins: 40,
  ),
  ChallengeDefinition(
    id: 'score.5000',
    title: 'Reach 5000 points',
    kind: ChallengeKind.score,
    target: 5000,
    rewardCoins: 50,
  ),
  ChallengeDefinition(
    id: 'combo.5',
    title: 'Reach a combo of 5',
    kind: ChallengeKind.combo,
    target: 5,
    rewardCoins: 5,
  ),
  ChallengeDefinition(
    id: 'combo.10',
    title: 'Reach a combo of 10',
    kind: ChallengeKind.combo,
    target: 10,
    rewardCoins: 10,
  ),
  ChallengeDefinition(
    id: 'combo.15',
    title: 'Reach a combo of 15',
    kind: ChallengeKind.combo,
    target: 15,
    rewardCoins: 15,
  ),
  ChallengeDefinition(
    id: 'combo.20',
    title: 'Reach a combo of 20',
    kind: ChallengeKind.combo,
    target: 20,
    rewardCoins: 25,
  ),
  ChallengeDefinition(
    id: 'combo.30',
    title: 'Reach a combo of 30',
    kind: ChallengeKind.combo,
    target: 30,
    rewardCoins: 40,
  ),
  ChallengeDefinition(
    id: 'clean.10',
    title: 'Sort 10 before a mistake',
    kind: ChallengeKind.cleanSorts,
    target: 10,
    rewardCoins: 10,
  ),
  ChallengeDefinition(
    id: 'clean.20',
    title: 'Sort 20 with no mistakes',
    kind: ChallengeKind.cleanSorts,
    target: 20,
    rewardCoins: 20,
  ),
  ChallengeDefinition(
    id: 'clean.35',
    title: 'Sort 35 with no mistakes',
    kind: ChallengeKind.cleanSorts,
    target: 35,
    rewardCoins: 35,
  ),
  ChallengeDefinition(
    id: 'objects.25',
    title: 'Sort 25 objects',
    kind: ChallengeKind.objectsSorted,
    target: 25,
    rewardCoins: 8,
  ),
  ChallengeDefinition(
    id: 'objects.50',
    title: 'Sort 50 objects',
    kind: ChallengeKind.objectsSorted,
    target: 50,
    rewardCoins: 12,
  ),
  ChallengeDefinition(
    id: 'objects.75',
    title: 'Sort 75 objects',
    kind: ChallengeKind.objectsSorted,
    target: 75,
    rewardCoins: 15,
  ),
  ChallengeDefinition(
    id: 'objects.100',
    title: 'Sort 100 objects',
    kind: ChallengeKind.objectsSorted,
    target: 100,
    rewardCoins: 20,
  ),
  ChallengeDefinition(
    id: 'objects.200',
    title: 'Sort 200 objects',
    kind: ChallengeKind.objectsSorted,
    target: 200,
    rewardCoins: 30,
  ),
  ChallengeDefinition(
    id: 'objects.400',
    title: 'Sort 400 objects',
    kind: ChallengeKind.objectsSorted,
    target: 400,
    rewardCoins: 40,
  ),
  ChallengeDefinition(
    id: 'timed.200',
    title: 'Score 200 within 40 seconds',
    kind: ChallengeKind.scoreWithin,
    target: 200,
    withinSeconds: 40,
    rewardCoins: 15,
  ),
  ChallengeDefinition(
    id: 'timed.500',
    title: 'Score 500 within 70 seconds',
    kind: ChallengeKind.scoreWithin,
    target: 500,
    withinSeconds: 70,
    rewardCoins: 25,
  ),
  ChallengeDefinition(
    id: 'timed.1000',
    title: 'Score 1000 within 120 seconds',
    kind: ChallengeKind.scoreWithin,
    target: 1000,
    withinSeconds: 120,
    rewardCoins: 40,
  ),
  ChallengeDefinition(
    id: 'careful.300',
    title: 'Score 300 with at most 1 mistake',
    kind: ChallengeKind.scoreWithMistakes,
    target: 300,
    maxMistakes: 1,
    rewardCoins: 20,
  ),
  ChallengeDefinition(
    id: 'careful.600',
    title: 'Score 600 with at most 2 mistakes',
    kind: ChallengeKind.scoreWithMistakes,
    target: 600,
    maxMistakes: 2,
    rewardCoins: 30,
  ),
  ChallengeDefinition(
    id: 'games.1',
    title: 'Finish a round',
    kind: ChallengeKind.gamesPlayed,
    target: 1,
    rewardCoins: 5,
  ),
  ChallengeDefinition(
    id: 'games.5',
    title: 'Finish 5 rounds',
    kind: ChallengeKind.gamesPlayed,
    target: 5,
    rewardCoins: 15,
  ),
  ChallengeDefinition(
    id: 'games.15',
    title: 'Finish 15 rounds',
    kind: ChallengeKind.gamesPlayed,
    target: 15,
    rewardCoins: 30,
  ),
  ChallengeDefinition(
    id: 'perfect.10',
    title: 'Make 10 perfect sorts in one round',
    kind: ChallengeKind.perfectSorts,
    target: 10,
    rewardCoins: 20,
  ),
  ChallengeDefinition(
    id: 'perfect.30',
    title: 'Make 30 perfect sorts in one round',
    kind: ChallengeKind.perfectSorts,
    target: 30,
    rewardCoins: 40,
  ),
  ChallengeDefinition(
    id: 'bombs.3',
    title: 'Let 3 bombs pass in one round',
    kind: ChallengeKind.bombsDodged,
    target: 3,
    rewardCoins: 25,
  ),
  ChallengeDefinition(
    id: 'fever.1',
    title: 'Reach fever',
    kind: ChallengeKind.fevers,
    target: 1,
    rewardCoins: 20,
  ),
  ChallengeDefinition(
    id: 'fever.3',
    title: 'Reach fever 3 times in one round',
    kind: ChallengeKind.fevers,
    target: 3,
    rewardCoins: 45,
  ),
  ChallengeDefinition(
    id: 'survive.60',
    title: 'Reach the second belt',
    kind: ChallengeKind.surviveSeconds,
    target: 60,
    rewardCoins: 25,
  ),
  ChallengeDefinition(
    id: 'survive.150',
    title: 'Reach the fifth color',
    kind: ChallengeKind.surviveSeconds,
    target: 150,
    rewardCoins: 50,
  ),
];

ChallengeDefinition? challengeById(String id) {
  for (final ChallengeDefinition challenge in challengeCatalog) {
    if (challenge.id == id) {
      return challenge;
    }
  }
  return null;
}

bool challengeMet(
  ChallengeDefinition challenge,
  RoundResult result, {
  required int totalGames,
}) {
  return switch (challenge.kind) {
    ChallengeKind.score => result.score >= challenge.target,
    ChallengeKind.combo => result.bestCombo >= challenge.target,
    ChallengeKind.cleanSorts => result.bestCleanStreak >= challenge.target,
    ChallengeKind.objectsSorted => result.objectsSorted >= challenge.target,
    ChallengeKind.scoreWithin => result.reachedScoreWithin(
      challenge.target,
      challenge.withinSeconds ?? 0,
    ),
    ChallengeKind.scoreWithMistakes =>
      result.score >= challenge.target &&
          result.mistakes <= (challenge.maxMistakes ?? 0),
    ChallengeKind.gamesPlayed => totalGames >= challenge.target,
    ChallengeKind.perfectSorts => result.perfectSorts >= challenge.target,
    ChallengeKind.bombsDodged => result.bombsDodged >= challenge.target,
    ChallengeKind.fevers => result.feversReached >= challenge.target,
    ChallengeKind.surviveSeconds => result.durationSeconds >= challenge.target,
  };
}

/// Ids in [challengeCatalog] order that are newly met and not in [already].
List<String> newlyCompletedChallenges({
  required RoundResult result,
  required int totalGames,
  required Iterable<String> already,
}) {
  final Set<String> done = Set<String>.of(already);
  final List<String> fresh = <String>[];
  for (final ChallengeDefinition challenge in challengeCatalog) {
    if (done.contains(challenge.id)) {
      continue;
    }
    if (challengeMet(challenge, result, totalGames: totalGames)) {
      fresh.add(challenge.id);
    }
  }
  return fresh;
}
