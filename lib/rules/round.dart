import 'dart:math';

import 'package:tangle/rules/belt_object.dart';
import 'package:tangle/rules/classification.dart';
import 'package:tangle/rules/object_color.dart';
import 'package:tangle/rules/round_config.dart';
import 'package:tangle/rules/spawn_schedule.dart';

/// Whether the player can still sort objects.
enum RoundStatus { playing, gameOver }

/// One endless round at the speed and interval in [config].
///
/// The lead object is the one closest to the classification end. A container
/// press classifies only that object. Reaching the end unresolved spends a
/// life, the same as a wrong color. At zero lives the round stops.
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
       score = 0,
       lives = config.startingLives,
       _status = RoundStatus.playing;

  final RoundConfig config;
  final Random _random;
  final List<ObjectColor>? _scriptedColors;
  final SpawnSchedule _schedule;
  final List<BeltObject> _objects = <BeltObject>[];

  int score;
  int lives;
  RoundStatus _status;
  int _nextId = 1;
  int _scriptIndex = 0;
  bool _started = false;

  RoundStatus get status => _status;

  bool get isGameOver => _status == RoundStatus.gameOver;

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

  /// Places the opening object and arms the constant spawn clock.
  void begin() {
    if (_started || isGameOver) {
      return;
    }
    _started = true;
    spawn();
  }

  /// Starts a fresh round: 0 points, full lives, one new opening object.
  void restart() {
    score = 0;
    lives = config.startingLives;
    _status = RoundStatus.playing;
    _objects.clear();
    _schedule.reset();
    _scriptIndex = 0;
    _started = false;
    begin();
  }

  /// Puts one object on the belt. Returns null when the round is over.
  BeltObject? spawn({ObjectColor? color, double position = 0}) {
    if (isGameOver) {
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
  /// A correct color scores [RoundConfig.pointsPerCorrect] and removes the
  /// object. A wrong color removes it and spends one life. A second call with
  /// no lead object, and any call after game over, is ignored.
  ClassificationResult classify(ObjectColor container) {
    if (isGameOver) {
      return _ignored();
    }
    final BeltObject? current = lead;
    if (current == null) {
      return _ignored();
    }
    _objects.remove(current);
    if (current.color == container) {
      score += config.pointsPerCorrect;
      return ClassificationResult(
        verdict: ClassificationVerdict.correct,
        pointsAwarded: config.pointsPerCorrect,
        score: score,
        lives: lives,
        roundEnded: false,
      );
    }
    _loseLife();
    return ClassificationResult(
      verdict: ClassificationVerdict.wrong,
      pointsAwarded: 0,
      score: score,
      lives: lives,
      roundEnded: isGameOver,
    );
  }

  /// Moves the belt, resolves objects that fell off the end, then spawns.
  ///
  /// New objects appear at the spawn end, so they cannot leave on the same
  /// step. A round that is over does not move or spawn.
  void tick(double dt) {
    if (isGameOver || dt <= 0) {
      return;
    }
    final double step = config.beltSpeed * dt;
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

  void _resolveExits() {
    while (!isGameOver) {
      final BeltObject? current = lead;
      if (current == null || current.position < config.beltLength) {
        break;
      }
      _objects.remove(current);
      _loseLife();
    }
    if (isGameOver) {
      _objects.removeWhere(
        (BeltObject object) => object.position >= config.beltLength,
      );
    }
  }

  void _loseLife() {
    if (isGameOver) {
      return;
    }
    lives -= 1;
    if (lives <= 0) {
      lives = 0;
      _status = RoundStatus.gameOver;
    }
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
