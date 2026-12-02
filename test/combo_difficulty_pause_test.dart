import 'package:flutter_test/flutter_test.dart';
import 'package:tangle/rules/classification.dart';
import 'package:tangle/rules/combo.dart';
import 'package:tangle/rules/difficulty.dart';
import 'package:tangle/rules/future_object_hooks.dart';
import 'package:tangle/rules/object_color.dart';
import 'package:tangle/rules/round.dart';
import 'package:tangle/rules/round_config.dart';
import 'package:tangle/rules/round_transitions.dart';

void main() {
  Round quiet({
    double beltSpeed = 1,
    double spawnInterval = 30,
    List<DifficultyStep> steps = const <DifficultyStep>[],
    List<ComboMilestone>? milestones,
    double slowMotionFactor = 0.5,
  }) {
    return Round(
      config: RoundConfig(
        beltSpeed: beltSpeed,
        spawnInterval: spawnInterval,
        difficultySteps: steps,
        slowMotionFactor: slowMotionFactor,
        combos: milestones == null ? defaultComboTable : ComboTable(milestones),
      ),
    );
  }

  test('a correct sort scores 10 times the current multiplier', () {
    final Round round = quiet();
    for (var i = 0; i < 4; i++) {
      round.spawn(color: ObjectColor.red, position: 0.2);
      final ClassificationResult result = round.classify(ObjectColor.red);
      expect(result.pointsAwarded, 10);
      expect(result.milestone, isFalse);
    }
    expect(round.combo, 4);
    expect(round.score, 40);

    round.spawn(color: ObjectColor.red, position: 0.2);
    final ClassificationResult fifth = round.classify(ObjectColor.red);
    expect(fifth.pointsAwarded, 20);
    expect(fifth.combo, 5);
    expect(fifth.multiplier, 2);
    expect(fifth.milestone, isTrue);
    expect(round.score, 60);

    round.spawn(color: ObjectColor.red, position: 0.2);
    expect(round.classify(ObjectColor.red).pointsAwarded, 20);
    expect(round.combo, 6);
  });

  test('extra milestones are config and do not need a new rule class', () {
    final Round round = quiet(
      milestones: const <ComboMilestone>[
        ComboMilestone(streak: 3, multiplier: 5),
      ],
    );
    for (var i = 0; i < 2; i++) {
      round.spawn(color: ObjectColor.blue, position: 0.2);
      expect(round.classify(ObjectColor.blue).pointsAwarded, 10);
    }
    round.spawn(color: ObjectColor.blue, position: 0.2);
    final ClassificationResult third = round.classify(ObjectColor.blue);
    expect(third.pointsAwarded, 50);
    expect(third.milestone, isTrue);
    expect(round.multiplier, 5);
  });

  test('a milestone does not block the next classification', () {
    final Round round = quiet();
    for (var i = 0; i < 5; i++) {
      round.spawn(color: ObjectColor.yellow, position: 0.3);
      round.classify(ObjectColor.yellow);
    }
    round.spawn(color: ObjectColor.yellow, position: 0.3);
    final ClassificationResult next = round.classify(ObjectColor.yellow);
    expect(next.verdict, ClassificationVerdict.correct);
    expect(next.pointsAwarded, 20);
    expect(round.combo, 6);
  });

  test(
    'a wrong color or a missed object resets the combo and spends a life',
    () {
      final Round round = quiet();
      round.spawn(color: ObjectColor.red, position: 0.2);
      round.classify(ObjectColor.red);
      round.spawn(color: ObjectColor.red, position: 0.2);
      round.classify(ObjectColor.red);
      expect(round.combo, 2);

      round.spawn(color: ObjectColor.blue, position: 0.4);
      final ClassificationResult wrong = round.classify(ObjectColor.yellow);
      expect(wrong.verdict, ClassificationVerdict.wrong);
      expect(wrong.pointsAwarded, 0);
      expect(round.combo, 0);
      expect(round.lives, 2);
      expect(round.score, 20);

      round.spawn(color: ObjectColor.red, position: 0.2);
      round.classify(ObjectColor.red);
      expect(round.combo, 1);
      round.spawn(color: ObjectColor.yellow, position: 0.5);
      round.tick(0.6);
      expect(round.objects, isEmpty);
      expect(round.combo, 0);
      expect(round.lives, 1);
      expect(round.score, 30);
    },
  );

  test('default difficulty steps change one family at each threshold', () {
    expect(defaultDifficultySteps.length, greaterThan(1));
    for (var i = 0; i < defaultDifficultySteps.length; i++) {
      final DifficultyStep step = defaultDifficultySteps[i];
      expect(step.changesBoth, isFalse, reason: 'step $i touches both knobs');
      if (i > 0) {
        expect(
          step.atSeconds,
          greaterThan(defaultDifficultySteps[i - 1].atSeconds),
        );
      }
    }

    final Round round = Round(
      config: const RoundConfig(
        beltLength: 1000,
        startingLives: 30,
        spawnInterval: 30,
        difficultySteps: defaultDifficultySteps,
      ),
    );
    round.begin();
    var speed = round.beltSpeed;
    var interval = round.spawnInterval;
    expect(speed, 0.25);
    expect(interval, 30);

    for (final DifficultyStep step in defaultDifficultySteps) {
      round.tick(step.atSeconds - round.elapsed);
      final bool speedChanged = round.beltSpeed != speed;
      final bool intervalChanged = round.spawnInterval != interval;
      expect(speedChanged, step.changesSpeed);
      expect(intervalChanged, step.changesInterval);
      expect(speedChanged && intervalChanged, isFalse);
      if (step.beltSpeed != null) {
        expect(round.beltSpeed, step.beltSpeed);
      }
      if (step.spawnInterval != null) {
        expect(round.spawnInterval, step.spawnInterval);
      }
      expect(round.isGameOver, isFalse);
      speed = round.scheduledBeltSpeed;
      interval = round.spawnInterval;
    }
    expect(ObjectColor.values, hasLength(3));
    expect(round.difficultyStep, defaultDifficultySteps.length);
  });

  test('a step changes both families only when the config sets both', () {
    final Round round = quiet(
      steps: const <DifficultyStep>[
        DifficultyStep(atSeconds: 4, beltSpeed: 0.5, spawnInterval: 2),
      ],
    );
    round.tick(3.9);
    expect(round.beltSpeed, 1);
    expect(round.spawnInterval, 30);
    round.tick(0.1);
    expect(round.beltSpeed, 0.5);
    expect(round.spawnInterval, 2);
    expect(round.difficultyStep, 1);
  });

  test('pause freezes the belt and invalid jumps are refused', () {
    final Round round = quiet();
    round.spawn(color: ObjectColor.red, position: 0.2);
    round.tick(0.2);
    final double position = round.objects.single.position;
    final double elapsed = round.elapsed;
    final int score = round.score;

    expect(round.pause(), isTrue);
    expect(round.pause(), isFalse);
    expect(RoundTransitions.canResume(RoundStatus.playing), isFalse);
    round.tick(3);
    expect(
      round.classify(ObjectColor.red).verdict,
      ClassificationVerdict.ignored,
    );
    expect(round.objects.single.position, position);
    expect(round.elapsed, elapsed);
    expect(round.score, score);
    expect(round.lives, 3);
    expect(round.spawn(color: ObjectColor.blue), isNull);

    expect(round.resume(), isTrue);
    expect(round.resume(), isFalse);
    round.tick(0.1);
    expect(round.objects.single.position, greaterThan(position));

    round.classify(ObjectColor.blue);
    round.spawn(color: ObjectColor.red, position: 0.2);
    round.classify(ObjectColor.blue);
    round.spawn(color: ObjectColor.red, position: 0.2);
    round.classify(ObjectColor.blue);
    expect(round.isGameOver, isTrue);
    expect(round.pause(), isFalse);
    expect(round.resume(), isFalse);
    expect(RoundTransitions.canContinue(RoundStatus.gameOver), isTrue);
    expect(RoundTransitions.canEnd(RoundStatus.paused), isFalse);
  });

  test('future object hooks are named and unused by the round', () {
    expect(FutureObjectHook.values, hasLength(5));
    final Round round = quiet();
    round.spawn(color: ObjectColor.red, position: 0.2);
    round.classify(ObjectColor.red);
    expect(round.score, 10);
    expect(round.lives, 3);
  });
}
