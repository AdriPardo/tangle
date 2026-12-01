/// One moment in a round when belt speed, spawn interval, or both change.
///
/// Color count is not a field. A step that sets both numbers is legal only
/// when the config says so. The default schedule never does that.
///
/// [atSeconds] is elapsed playing time. Paused time does not count. Omit a
/// value to leave that family alone.
class DifficultyStep {
  const DifficultyStep({
    required this.atSeconds,
    this.beltSpeed,
    this.spawnInterval,
  }) : assert(atSeconds >= 0, 'atSeconds must be >= 0'),
       assert(
         beltSpeed != null || spawnInterval != null,
         'a step must change a value',
       ),
       assert(beltSpeed == null || beltSpeed > 0, 'beltSpeed must be positive'),
       assert(
         spawnInterval == null || spawnInterval > 0,
         'spawnInterval must be positive',
       );

  final double atSeconds;
  final double? beltSpeed;
  final double? spawnInterval;

  bool get changesSpeed => beltSpeed != null;

  bool get changesInterval => spawnInterval != null;

  bool get changesBoth => changesSpeed && changesInterval;
}

/// Plays the schedule forward. The round owns one of these.
class DifficultyCursor {
  DifficultyCursor({
    required this.beltSpeed,
    required this.spawnInterval,
    required this.steps,
  });

  final List<DifficultyStep> steps;
  double beltSpeed;
  double spawnInterval;
  int applied = 0;

  /// Applies every step whose time is at or before [elapsedSeconds].
  ///
  /// Steps are read in list order. The default list is sorted and each entry
  /// touches one family, so crossing one threshold changes one number.
  void catchUp(double elapsedSeconds) {
    while (applied < steps.length &&
        elapsedSeconds >= steps[applied].atSeconds) {
      final DifficultyStep step = steps[applied];
      final double? speed = step.beltSpeed;
      final double? interval = step.spawnInterval;
      if (speed != null) {
        beltSpeed = speed;
      }
      if (interval != null) {
        spawnInterval = interval;
      }
      applied += 1;
    }
  }

  void reset({required double beltSpeed, required double spawnInterval}) {
    this.beltSpeed = beltSpeed;
    this.spawnInterval = spawnInterval;
    applied = 0;
  }
}

/// Rising speed and a tighter spawn gap, on alternating steps.
///
/// The opening values stay on [RoundConfig]: 0.25 belt lengths per second and
/// a 1.6 second gap. Objects still have about two seconds to read at the last
/// step. Active colors stay at three for the whole list.
const List<DifficultyStep> defaultDifficultySteps = <DifficultyStep>[
  DifficultyStep(atSeconds: 25, beltSpeed: 0.30),
  DifficultyStep(atSeconds: 50, spawnInterval: 1.35),
  DifficultyStep(atSeconds: 80, beltSpeed: 0.36),
  DifficultyStep(atSeconds: 110, spawnInterval: 1.15),
  DifficultyStep(atSeconds: 145, beltSpeed: 0.42),
  DifficultyStep(atSeconds: 180, spawnInterval: 1.0),
  DifficultyStep(atSeconds: 220, beltSpeed: 0.48),
];
