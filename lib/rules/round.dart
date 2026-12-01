import 'dart:math';

import 'package:tangle/rules/belt_object.dart';
import 'package:tangle/rules/classification.dart';
import 'package:tangle/rules/difficulty.dart';
import 'package:tangle/rules/object_color.dart';
import 'package:tangle/rules/round_config.dart';
import 'package:tangle/rules/round_event.dart';
import 'package:tangle/rules/round_result.dart';
import 'package:tangle/rules/round_transitions.dart';
import 'package:tangle/rules/spawn_schedule.dart';

export 'package:tangle/rules/round_transitions.dart' show RoundStatus;

/// One endless round.
///
/// The lead object is the one closest to the classification end. A container
/// press classifies only that object. Reaching the end unresolved spends a
/// life, the same as a wrong color. Either mistake clears the combo. At zero
/// lives the round stops.
///
/// Belt speed and the spawn gap follow [RoundConfig.difficultySteps]. Paused
/// time does not move objects, spawn, or change lives and score.
class Round {
  Round({
    this.config = const RoundConfig(),
    Random? random,
    List<ObjectColor>? scriptedColors,
  }) : _random = random ?? Random(),
       _scriptedColors = scriptedColors == null
           ? null
           : List<ObjectColor>.of(scriptedColors),
       _schedule = SpawnSchedule(interval: config.spawnInterval),
       _difficulty = DifficultyCursor(
         beltSpeed: config.beltSpeed,
         spawnInterval: config.spawnInterval,
         steps: config.difficultySteps,
       ),
       score = 0,
       lives = config.startingLives,
       _status = RoundStatus.playing;

  final RoundConfig config;
  final Random _random;
  final List<ObjectColor>? _scriptedColors;
  final SpawnSchedule _schedule;
  final DifficultyCursor _difficulty;
  final List<BeltObject> _objects = <BeltObject>[];
  final List<ScoreMark> _scoreMarks = <ScoreMark>[];

  int score;
  int lives;
  RoundStatus _status;
  int _nextId = 1;
  int _scriptIndex = 0;
  bool _started = false;

  int combo = 0;
  int bestCombo = 0;
  int cleanStreak = 0;
  int bestCleanStreak = 0;
  int mistakes = 0;
  int objectsSorted = 0;
  double elapsed = 0;
  int eventSerial = 0;
  int milestonesReached = 0;
  RoundEvent lastEvent = RoundEvent.none;
  bool lastEventMilestone = false;
  bool secondChanceUsed = false;
  bool continueUsed = false;

  double _slowUntil = -1;

  RoundStatus get status => _status;

  bool get isGameOver => _status == RoundStatus.gameOver;

  bool get isPaused => _status == RoundStatus.paused;

  bool get slowMotionActive => elapsed < _slowUntil;

  /// Speed the belt is using right now, including slow motion.
  double get beltSpeed {
    final double scheduled = _difficulty.beltSpeed;
    if (!slowMotionActive) {
      return scheduled;
    }
    return scheduled * config.slowMotionFactor;
  }

  /// Scheduled speed, before the slow-motion factor.
  double get scheduledBeltSpeed => _difficulty.beltSpeed;

  double get spawnInterval => _difficulty.spawnInterval;

  /// How many difficulty steps have been applied. Zero at the opening values.
  int get difficultyStep => _difficulty.applied;

  int get multiplier => config.combos.multiplierFor(combo);

  /// Objects currently on the belt, oldest spawn first.
  ///
  /// The list is live. Do not add, remove, or reorder it.
  List<BeltObject> get objects => _objects;

  /// The object closest to the classification end, or null when the belt is empty.
  ///
  /// Equal positions defer to the older object (the smaller id).
  BeltObject? get lead {
    BeltObject? best;
    for (final BeltObject object in _objects) {
      if (best == null ||
          object.position > best.position ||
          (object.position == best.position && object.id < best.id)) {
        best = object;
      }
    }
    return best;
  }

  /// Places the opening object and arms the spawn clock.
  void begin() {
    if (_started || isGameOver) {
      return;
    }
    _started = true;
    spawn();
  }

  /// Starts a fresh round: 0 points, full lives, combo cleared, opening speed.
  void restart() {
    score = 0;
    lives = config.startingLives;
    _status = RoundStatus.playing;
    _objects.clear();
    _scoreMarks.clear();
    _schedule.reset(interval: config.spawnInterval);
    _difficulty.reset(
      beltSpeed: config.beltSpeed,
      spawnInterval: config.spawnInterval,
    );
    _scriptIndex = 0;
    _started = false;
    combo = 0;
    bestCombo = 0;
    cleanStreak = 0;
    bestCleanStreak = 0;
    mistakes = 0;
    objectsSorted = 0;
    elapsed = 0;
    eventSerial = 0;
    milestonesReached = 0;
    lastEvent = RoundEvent.none;
    lastEventMilestone = false;
    secondChanceUsed = false;
    continueUsed = false;
    _slowUntil = -1;
    begin();
  }

  /// Freezes belt time. False when the round is not playing.
  bool pause() {
    if (!RoundTransitions.canPause(_status)) {
      return false;
    }
    _status = RoundStatus.paused;
    return true;
  }

  /// Continues a paused round. False from playing or game over.
  bool resume() {
    if (!RoundTransitions.canResume(_status)) {
      return false;
    }
    _status = RoundStatus.playing;
    return true;
  }

  /// Restores one life, once, while the round is still playing.
  bool restoreOneLife() {
    if (_status != RoundStatus.playing || secondChanceUsed) {
      return false;
    }
    if (lives <= 0 || lives >= config.startingLives) {
      return false;
    }
    secondChanceUsed = true;
    lives += 1;
    return true;
  }

  /// Slows the scheduled belt speed until [seconds] of playing time pass.
  ///
  /// Pausing freezes the timer. A second call while it is already running
  /// does nothing, so one charge cannot stack.
  bool startSlowMotion({double? seconds}) {
    if (_status != RoundStatus.playing || slowMotionActive) {
      return false;
    }
    final double duration = seconds ?? config.slowMotionSeconds;
    if (duration <= 0) {
      return false;
    }
    _slowUntil = elapsed + duration;
    return true;
  }

  /// Returns from game over with one life, once. Score and combo stay as they
  /// were. This is the only jump out of game over besides [restart].
  bool continueOnce() {
    if (!RoundTransitions.canContinue(_status) || continueUsed) {
      return false;
    }
    continueUsed = true;
    lives = 1;
    _status = RoundStatus.playing;
    return true;
  }

  /// Puts one object on the belt. Returns null when the round is over or paused.
  BeltObject? spawn({ObjectColor? color, double position = 0}) {
    if (_status != RoundStatus.playing) {
      return null;
    }
    final BeltObject object = BeltObject(
      id: _nextId,
      color: color ?? _nextColor(),
      position: position < 0 ? 0 : position,
    );
    _nextId += 1;
    _objects.add(object);
    return object;
  }

  /// Classifies the lead object into [container].
  ///
  /// A correct color scores [RoundConfig.pointsPerCorrect] times the current
  /// combo multiplier and removes the object. The sort that reaches a
  /// milestone already uses that multiplier. A wrong color removes the object,
  /// spends one life, and clears the combo. A second call with no lead object,
  /// a call while paused, and any call after game over, is ignored.
  ClassificationResult classify(ObjectColor container) {
    if (_status != RoundStatus.playing) {
      return _ignored();
    }
    final BeltObject? current = lead;
    if (current == null) {
      return _ignored();
    }
    _objects.remove(current);
    if (current.color == container) {
      return _scoreCorrect();
    }
    _registerMistake(exited: false);
    return ClassificationResult(
      verdict: ClassificationVerdict.wrong,
      pointsAwarded: 0,
      score: score,
      lives: lives,
      roundEnded: isGameOver,
      combo: combo,
      multiplier: multiplier,
    );
  }

  /// Moves the belt, resolves objects that fell off the end, then spawns.
  ///
  /// New objects appear at the spawn end, so they cannot leave on the same
  /// step. A round that is paused or over does not move or spawn.
  void tick(double dt) {
    if (_status != RoundStatus.playing || dt <= 0) {
      return;
    }
    elapsed += dt;
    final double intervalBefore = spawnInterval;
    _difficulty.catchUp(elapsed);
    if (spawnInterval != intervalBefore) {
      _schedule.retarget(spawnInterval);
    }
    final double step = beltSpeed * dt;
    for (final BeltObject object in _objects) {
      object.position += step;
    }
    _resolveExits();
    if (isGameOver) {
      return;
    }
    final int due = _schedule.advance(dt);
    for (var i = 0; i < due; i++) {
      spawn();
    }
  }

  RoundResult toResult() {
    return RoundResult(
      score: score,
      bestCombo: bestCombo,
      bestCleanStreak: bestCleanStreak,
      mistakes: mistakes,
      objectsSorted: objectsSorted,
      durationSeconds: elapsed,
      difficultyStep: difficultyStep,
      scoreMarks: List<ScoreMark>.of(_scoreMarks),
      gameOver: isGameOver,
    );
  }

  ClassificationResult _scoreCorrect() {
    combo += 1;
    if (combo > bestCombo) {
      bestCombo = combo;
    }
    cleanStreak += 1;
    if (cleanStreak > bestCleanStreak) {
      bestCleanStreak = cleanStreak;
    }
    objectsSorted += 1;
    final int nextMultiplier = config.combos.multiplierFor(combo);
    final int points = config.pointsPerCorrect * nextMultiplier;
    final bool milestone = config.combos.isMilestone(combo);
    score += points;
    if (milestone) {
      milestonesReached += 1;
    }
    _scoreMarks.add(ScoreMark(score: score, elapsedSeconds: elapsed));
    lastEvent = RoundEvent.correct;
    lastEventMilestone = milestone;
    eventSerial += 1;
    return ClassificationResult(
      verdict: ClassificationVerdict.correct,
      pointsAwarded: points,
      score: score,
      lives: lives,
      roundEnded: false,
      combo: combo,
      multiplier: nextMultiplier,
      milestone: milestone,
    );
  }

  void _resolveExits() {
    while (!isGameOver) {
      final BeltObject? current = lead;
      if (current == null || current.position < config.beltLength) {
        break;
      }
      _objects.remove(current);
      _registerMistake(exited: true);
    }
    if (isGameOver) {
      _objects.removeWhere(
        (BeltObject object) => object.position >= config.beltLength,
      );
    }
  }

  void _registerMistake({required bool exited}) {
    if (_status != RoundStatus.playing) {
      return;
    }
    combo = 0;
    cleanStreak = 0;
    mistakes += 1;
    lastEventMilestone = false;
    lives -= 1;
    if (lives <= 0) {
      lives = 0;
      _status = RoundStatus.gameOver;
      lastEvent = RoundEvent.gameOver;
    } else {
      lastEvent = exited ? RoundEvent.miss : RoundEvent.wrong;
    }
    eventSerial += 1;
  }

  ClassificationResult _ignored() {
    return ClassificationResult.ignored(
      score: score,
      lives: lives,
      roundEnded: isGameOver,
    );
  }

  ObjectColor _nextColor() {
    final List<ObjectColor>? scripted = _scriptedColors;
    if (scripted != null && _scriptIndex < scripted.length) {
      final ObjectColor color = scripted[_scriptIndex];
      _scriptIndex += 1;
      return color;
    }
    return ObjectColor.values[_random.nextInt(ObjectColor.values.length)];
  }
}
