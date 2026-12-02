import 'package:tangle/rules/combo.dart';
import 'package:tangle/rules/difficulty.dart';

/// Balance for one endless round.
///
/// Positions along the belt are measured in belt lengths: 0 is the spawn end
/// and [beltLength] is the classification end. [beltSpeed] and [spawnInterval]
/// are the opening values. [difficultySteps] replaces them as playing time
/// advances. Those steps do not change how many colors are active.
///
/// A correct sort scores [pointsPerCorrect] times the combo multiplier.
class RoundConfig {
  const RoundConfig({
    this.pointsPerCorrect = 10,
    this.startingLives = 3,
    this.beltLength = 1,
    this.beltSpeed = 0.25,
    this.spawnInterval = 1.6,
    this.combos = defaultComboTable,
    this.difficultySteps = defaultDifficultySteps,
    this.slowMotionFactor = 0.55,
    this.slowMotionSeconds = 6,
  }) : assert(pointsPerCorrect >= 0, 'pointsPerCorrect must be >= 0'),
       assert(startingLives > 0, 'startingLives must be positive'),
       assert(beltLength > 0, 'beltLength must be positive'),
       assert(beltSpeed > 0, 'beltSpeed must be positive'),
       assert(spawnInterval > 0, 'spawnInterval must be positive'),
       assert(
         slowMotionFactor > 0 && slowMotionFactor <= 1,
         'slowMotionFactor must be in (0, 1]',
       ),
       assert(slowMotionSeconds > 0, 'slowMotionSeconds must be positive');

  final int pointsPerCorrect;
  final int startingLives;
  final double beltLength;

  /// Opening belt speed, in belt lengths per second, before any step.
  final double beltSpeed;

  /// Opening seconds between objects after the one that starts the round.
  final double spawnInterval;

  final ComboTable combos;
  final List<DifficultyStep> difficultySteps;

  /// Fraction of the scheduled speed used while slow motion is running.
  final double slowMotionFactor;
  final double slowMotionSeconds;

  /// Seconds an object takes to cross at the opening speed.
  double get secondsToCross => beltLength / beltSpeed;
}
