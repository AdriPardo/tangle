import 'package:tangle/rules/object_color.dart';

/// One moment in a round when the schedule changes one thing.
///
/// A step may change belt speed, the spawn interval, how many colors are
/// active, how many belts run, or unlock a special object. [atSeconds] is
/// elapsed playing time; paused time does not count. Omit a value to leave
/// that family alone. A step that sets both speed and interval is legal only
/// when the config says so. The default schedule never does that.
class DifficultyStep {
  const DifficultyStep({
    required this.atSeconds,
    this.beltSpeed,
    this.spawnInterval,
    this.colors,
    this.lanes,
    this.unlock,
  }) : assert(atSeconds >= 0, 'atSeconds must be >= 0'),
       assert(
         beltSpeed != null ||
             spawnInterval != null ||
             colors != null ||
             lanes != null ||
             unlock != null,
         'a step must change a value',
       ),
       assert(beltSpeed == null || beltSpeed > 0, 'beltSpeed must be positive'),
       assert(
         spawnInterval == null || spawnInterval > 0,
         'spawnInterval must be positive',
       ),
       assert(colors == null || colors >= 2, 'colors must be >= 2'),
       assert(lanes == null || lanes >= 1, 'lanes must be >= 1');

  final double atSeconds;
  final double? beltSpeed;
  final double? spawnInterval;

  /// How many of [ObjectColor.values] are active, counted from the left.
  final int? colors;

  /// How many belts run side by side.
  final int? lanes;

  /// A special object that may appear from this step on.
  final ObjectKind? unlock;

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
    this.colors = 3,
    this.lanes = 1,
  }) : _openingColors = colors,
       _openingLanes = lanes;

  final List<DifficultyStep> steps;
  final int _openingColors;
  final int _openingLanes;
  double beltSpeed;
  double spawnInterval;
  int colors;
  int lanes;
  final Set<ObjectKind> unlocked = <ObjectKind>{};
  int applied = 0;

  /// Steps applied by the latest [catchUp], in order. Cleared on each call.
  final List<DifficultyStep> fresh = <DifficultyStep>[];

  /// Applies every step whose time is at or before [elapsedSeconds].
  void catchUp(double elapsedSeconds) {
    fresh.clear();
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
      final int? nextColors = step.colors;
      if (nextColors != null) {
        colors = nextColors.clamp(2, ObjectColor.values.length);
      }
      final int? nextLanes = step.lanes;
      if (nextLanes != null) {
        lanes = nextLanes.clamp(1, 2);
      }
      final ObjectKind? kind = step.unlock;
      if (kind != null) {
        unlocked.add(kind);
      }
      fresh.add(step);
      applied += 1;
    }
  }

  void reset({required double beltSpeed, required double spawnInterval}) {
    this.beltSpeed = beltSpeed;
    this.spawnInterval = spawnInterval;
    colors = _openingColors;
    lanes = _openingLanes;
    unlocked.clear();
    fresh.clear();
    applied = 0;
  }
}

/// The endless ramp. Every step changes one thing, and something new shows up
/// roughly every 15 to 30 seconds so the round keeps changing:
///
/// - 0–25 s: three colors, one belt, speeding up.
/// - 25 s: wild objects. 38 s: a fourth color (green).
/// - 60 s: a second belt that runs faster than the first.
/// - 78 s: bombs. 105 s: coins. 125 s: chameleons. 150 s: a fifth color.
/// - Then speed and spawn gap tighten until 560 s of schedule. A strong
///   player's clock runs faster (see `adaptive_pace.dart`), so they get there.
const List<DifficultyStep> defaultDifficultySteps = <DifficultyStep>[
  DifficultyStep(atSeconds: 8, beltSpeed: 0.31),
  DifficultyStep(atSeconds: 16, spawnInterval: 1.25),
  DifficultyStep(atSeconds: 25, unlock: ObjectKind.wild),
  DifficultyStep(atSeconds: 30, beltSpeed: 0.34),
  DifficultyStep(atSeconds: 38, colors: 4),
  DifficultyStep(atSeconds: 50, spawnInterval: 1.15),
  DifficultyStep(atSeconds: 60, lanes: 2),
  DifficultyStep(atSeconds: 70, beltSpeed: 0.36),
  DifficultyStep(atSeconds: 78, unlock: ObjectKind.bomb),
  DifficultyStep(atSeconds: 92, spawnInterval: 1.05),
  DifficultyStep(atSeconds: 105, unlock: ObjectKind.coin),
  DifficultyStep(atSeconds: 112, beltSpeed: 0.39),
  DifficultyStep(atSeconds: 125, unlock: ObjectKind.chameleon),
  DifficultyStep(atSeconds: 138, spawnInterval: 0.98),
  DifficultyStep(atSeconds: 150, colors: 5),
  DifficultyStep(atSeconds: 170, beltSpeed: 0.42),
  DifficultyStep(atSeconds: 195, spawnInterval: 0.9),
  DifficultyStep(atSeconds: 225, beltSpeed: 0.45),
  DifficultyStep(atSeconds: 260, spawnInterval: 0.84),
  DifficultyStep(atSeconds: 300, beltSpeed: 0.48),
  DifficultyStep(atSeconds: 330, spawnInterval: 0.8),
  DifficultyStep(atSeconds: 360, beltSpeed: 0.51),
  DifficultyStep(atSeconds: 400, spawnInterval: 0.76),
  DifficultyStep(atSeconds: 440, beltSpeed: 0.54),
  DifficultyStep(atSeconds: 500, spawnInterval: 0.72),
  DifficultyStep(atSeconds: 560, beltSpeed: 0.57),
];
