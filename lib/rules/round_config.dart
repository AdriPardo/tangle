/// Balance for one endless round at constant difficulty.
///
/// Positions along the belt are measured in belt lengths: 0 is the spawn end
/// and [beltLength] is the classification end. [beltSpeed] is belt lengths per
/// second. [spawnInterval] is seconds between objects after the opening one.
class RoundConfig {
  const RoundConfig({
    this.pointsPerCorrect = 10,
    this.startingLives = 3,
    this.beltLength = 1,
    this.beltSpeed = 0.25,
    this.spawnInterval = 1.6,
  }) : assert(pointsPerCorrect >= 0, 'pointsPerCorrect must be >= 0'),
       assert(startingLives > 0, 'startingLives must be positive'),
       assert(beltLength > 0, 'beltLength must be positive'),
       assert(beltSpeed > 0, 'beltSpeed must be positive'),
       assert(spawnInterval > 0, 'spawnInterval must be positive');

  final int pointsPerCorrect;
  final int startingLives;
  final double beltLength;
  final double beltSpeed;
  final double spawnInterval;

  /// Seconds an object takes to travel from the spawn to the end.
  double get secondsToCross => beltLength / beltSpeed;
}
