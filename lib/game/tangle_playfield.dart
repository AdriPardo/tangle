import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'package:tangle/game/playfield_layout.dart';
import 'package:tangle/game/playfield_palette.dart';
import 'package:tangle/game/presentation.dart';
import 'package:tangle/rules/belt_object.dart';
import 'package:tangle/rules/classification.dart';
import 'package:tangle/rules/object_color.dart';
import 'package:tangle/rules/round.dart';
import 'package:tangle/rules/round_snapshot.dart';
import 'package:tangle/rules/tap_guard.dart';

/// Flame playfield for one round.
///
/// Drawing and pointer routing live here. Score, lives, and which object is
/// the lead live on [round]. A long frame is clamped so one hitch cannot shove
/// every object off the belt. Feedback never locks the next press.
class TanglePlayfield extends FlameGame {
  TanglePlayfield({Round? round, Presentation? presentation})
    : this._(round ?? Round(), presentation ?? Presentation.classic);

  TanglePlayfield._(this.round, this.presentation)
    : style = PlayfieldStyle(presentation),
      hud = ValueNotifier<RoundSnapshot>(_capture(round));

  final Round round;
  final Presentation presentation;
  final PlayfieldStyle style;

  /// Score, lives, and game over. The shell listens. The screen disposes it.
  final ValueNotifier<RoundSnapshot> hud;

  static const double _maxFrameStep = 0.1;
  static const double _feedbackSeconds = 0.32;

  final TapGuard _taps = TapGuard();
  final Map<ObjectColor, double> _positiveUntil = <ObjectColor, double>{};
  final Map<ObjectColor, double> _negativeUntil = <ObjectColor, double>{};
  final Map<int, double> _spawnedAt = <int, double>{};

  PlayfieldLayout? _layout;
  double _layoutW = double.nan;
  double _layoutH = double.nan;
  double _clock = 0;
  double _missUntil = 0;
  double _shake = 0;

  PlayfieldLayout get layout {
    final double width = hasLayout ? canvasSize.x : 0;
    final double height = hasLayout ? canvasSize.y : 0;
    final PlayfieldLayout? cached = _layout;
    if (cached != null && _layoutW == width && _layoutH == height) {
      return cached;
    }
    _layoutW = width;
    _layoutH = height;
    final PlayfieldLayout created = PlayfieldLayout(width, height);
    _layout = created;
    return created;
  }

  bool get showMissFlash => _clock < _missUntil;

  /// Horizontal belt shake. Containers are not moved, so taps stay put.
  double get shakeOffset {
    if (_shake <= 0) {
      return 0;
    }
    return math.sin(_clock * 46) * 5 * _shake;
  }

  bool binPositive(ObjectColor color) => _clock < (_positiveUntil[color] ?? 0);

  bool binNegative(ObjectColor color) => _clock < (_negativeUntil[color] ?? 0);

  @override
  Color backgroundColor() => presentation.background;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // World (0, 0) is the top-left of the canvas, matching the layout.
    camera.viewfinder.anchor = Anchor.topLeft;
    world.add(_Conveyor());
    world.add(_BeltObjects());
    for (final ObjectColor color in ObjectColor.values) {
      world.add(_ColorBin(color));
    }
    round.begin();
    _noteSpawns();
    _placeBins();
    _publish();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _layout = null;
    _placeBins();
  }

  @override
  void update(double dt) {
    // A paused round does not advance belt time. Passing 0 keeps the tree
    // mounted without moving stripes, spawns, or feedback clocks.
    if (round.isPaused) {
      super.update(0);
      return;
    }
    final double step = dt > _maxFrameStep ? _maxFrameStep : dt;
    if (step > 0) {
      _clock += step;
      if (_shake > 0) {
        _shake -= step * 3;
        if (_shake < 0) {
          _shake = 0;
        }
      }
      if (!round.isGameOver) {
        final int livesBefore = round.lives;
        round.tick(step);
        _noteSpawns();
        if (round.lives != livesBefore) {
          _missUntil = _clock + _feedbackSeconds;
          _shake = 1;
          _publish();
        }
      }
    }
    super.update(step);
  }

  /// Classifies the lead object on the first down of [pointerId].
  ///
  /// A repeated down for the same pointer is ignored. The release of that
  /// pointer, or a different pointer, can classify again on the same frame
  /// the previous object left. Nothing here waits for the flash to finish.
  void pressContainer(int pointerId, ObjectColor color) {
    if (!_taps.accept(pointerId) || round.status != RoundStatus.playing) {
      return;
    }
    final ClassificationResult result = round.classify(color);
    if (result.verdict == ClassificationVerdict.correct) {
      _flash(color, positive: true);
      _floatPoints(result.pointsAwarded, color);
      if (result.milestone) {
        _floatLabel('x${result.multiplier}', color);
      }
    } else if (result.verdict == ClassificationVerdict.wrong) {
      _flash(color, positive: false);
      _shake = 1;
    }
    _noteSpawns();
    _publish();
  }

  /// Freezes the round. False when it is not playing.
  bool pauseRound() {
    final bool paused = round.pause();
    if (paused) {
      _publish();
    }
    return paused;
  }

  /// Continues a paused round. False from any other status.
  bool resumeRound() {
    final bool resumed = round.resume();
    if (resumed) {
      _publish();
    }
    return resumed;
  }

  /// Pushes the current round numbers to the HUD after a booster or continue.
  void syncHud() {
    _noteSpawns();
    _publish();
  }

  void releasePointer(int pointerId) {
    _taps.release(pointerId);
  }

  /// New round in place: 0 points, full lives, a new opening object.
  void restart() {
    round.restart();
    _taps.clear();
    _positiveUntil.clear();
    _negativeUntil.clear();
    _missUntil = 0;
    _shake = 0;
    _spawnedAt.clear();
    _noteSpawns();
    final List<_FloatingPoints> labels = world.children
        .whereType<_FloatingPoints>()
        .toList();
    for (final _FloatingPoints label in labels) {
      label.removeFromParent();
    }
    _publish();
  }

  void _flash(ObjectColor color, {required bool positive}) {
    final double until = _clock + _feedbackSeconds;
    if (positive) {
      _positiveUntil[color] = until;
      _negativeUntil.remove(color);
    } else {
      _negativeUntil[color] = until;
      _positiveUntil.remove(color);
    }
  }

  void _floatPoints(int points, ObjectColor color) {
    if (points <= 0) {
      return;
    }
    _floatLabel('+$points', color);
  }

  void _floatLabel(String text, ObjectColor color) {
    if (!hasLayout) {
      return;
    }
    final BinFrame frame = layout.binFrame(color.index);
    world.add(
      _FloatingPoints(
        text: text,
        x: frame.left + frame.width / 2,
        y: frame.top - 4,
      ),
    );
  }

  void _noteSpawns() {
    final Set<int> live = <int>{};
    for (final BeltObject object in round.objects) {
      live.add(object.id);
      _spawnedAt.putIfAbsent(object.id, () => _clock);
    }
    _spawnedAt.removeWhere((int id, double _) => !live.contains(id));
  }

  double _objectScale(int id) {
    final double age = _clock - (_spawnedAt[id] ?? _clock);
    final double t = (age / 0.16).clamp(0.0, 1.0);
    return 0.72 + 0.28 * t;
  }

  void _placeBins() {
    if (!hasLayout || canvasSize.x <= 0 || canvasSize.y <= 0) {
      return;
    }
    final PlayfieldLayout frame = layout;
    for (final _ColorBin bin in world.children.whereType<_ColorBin>()) {
      final BinFrame rect = frame.binFrame(bin.color.index);
      bin.position.setValues(rect.left, rect.top);
      bin.size.setValues(rect.width, rect.height);
    }
  }

  void _publish() {
    final RoundSnapshot next = _capture(round);
    if (next == hud.value) {
      return;
    }
    hud.value = next;
  }
}

RoundSnapshot _capture(Round round) {
  return RoundSnapshot(
    score: round.score,
    lives: round.lives,
    startingLives: round.config.startingLives,
    isGameOver: round.isGameOver,
    combo: round.combo,
    multiplier: round.multiplier,
    isPaused: round.isPaused,
    milestonesReached: round.milestonesReached,
    eventSerial: round.eventSerial,
    lastEvent: round.lastEvent,
    lastEventMilestone: round.lastEventMilestone,
    slowMotion: round.slowMotionActive,
    difficultyStep: round.difficultyStep,
  );
}

class _Conveyor extends Component with HasGameReference<TanglePlayfield> {
  _Conveyor() : super(priority: 0);

  static const double _period = 28;
  double _offset = 0;

  @override
  void update(double dt) {
    if (game.round.isGameOver || game.round.isPaused || dt <= 0) {
      return;
    }
    final double pixelsPerSecond =
        game.layout.objectTravel * game.round.beltSpeed;
    _offset = (_offset + pixelsPerSecond * dt) % _period;
  }

  @override
  void render(Canvas canvas) {
    final PlayfieldLayout layout = game.layout;
    if (layout.beltWidth <= 1 || layout.beltHeight <= 1) {
      return;
    }
    final RRect belt = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        layout.beltLeft,
        layout.beltTop,
        layout.beltWidth,
        layout.beltHeight,
      ),
      Radius.circular(layout.beltWidth * 0.16),
    );
    canvas.save();
    canvas.translate(game.shakeOffset, 0);
    canvas.drawRRect(belt, game.style.belt);
    canvas.save();
    canvas.clipRRect(belt);
    const double stripeHeight = 12;
    for (
      double y = layout.beltTop - _period + _offset;
      y < layout.beltBottom;
      y += _period
    ) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            layout.beltLeft + 12,
            y,
            layout.beltWidth - 24,
            stripeHeight,
          ),
          const Radius.circular(6),
        ),
        game.style.stripe,
      );
    }
    _drawMotif(canvas, layout);
    canvas.restore();

    final double markTop = layout.beltBottom - 16;
    final RRect mark = RRect.fromRectAndRadius(
      Rect.fromLTWH(layout.beltLeft + 18, markTop, layout.beltWidth - 36, 8),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      mark,
      game.showMissFlash ? PlayfieldPaints.miss : PlayfieldPaints.endMark,
    );
    canvas.restore();
  }

  void _drawMotif(Canvas canvas, PlayfieldLayout layout) {
    final BackgroundMotif motif = game.presentation.backgroundMotif;
    if (motif == BackgroundMotif.plain) {
      return;
    }
    if (motif == BackgroundMotif.dots) {
      const double step = 22;
      for (
        double y = layout.beltTop + 16;
        y < layout.beltBottom - 10;
        y += step
      ) {
        canvas.drawCircle(
          Offset(layout.beltLeft + layout.beltWidth * 0.28, y),
          2.2,
          game.style.motif,
        );
        canvas.drawCircle(
          Offset(layout.beltLeft + layout.beltWidth * 0.72, y + 8),
          2.2,
          game.style.motif,
        );
      }
      return;
    }
    for (double y = layout.beltTop + 8; y < layout.beltBottom; y += 18) {
      canvas.drawRect(
        Rect.fromLTWH(layout.beltLeft + 8, y, 4, 8),
        game.style.motif,
      );
    }
  }
}

class _BeltObjects extends Component with HasGameReference<TanglePlayfield> {
  _BeltObjects() : super(priority: 1);

  @override
  void render(Canvas canvas) {
    final PlayfieldLayout layout = game.layout;
    final Round round = game.round;
    if (layout.beltWidth <= 1 || round.objects.isEmpty) {
      return;
    }
    final RRect belt = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        layout.beltLeft,
        layout.beltTop,
        layout.beltWidth,
        layout.beltHeight,
      ),
      Radius.circular(layout.beltWidth * 0.16),
    );
    canvas.save();
    canvas.translate(game.shakeOffset, 0);
    canvas.clipRRect(belt);
    final BeltObject? lead = round.lead;
    for (final BeltObject object in round.objects) {
      if (!identical(object, lead)) {
        _drawObject(canvas, layout, round, object, isLead: false);
      }
    }
    if (lead != null) {
      _drawObject(canvas, layout, round, lead, isLead: true);
    }
    canvas.restore();
  }

  void _drawObject(
    Canvas canvas,
    PlayfieldLayout layout,
    Round round,
    BeltObject object, {
    required bool isLead,
  }) {
    final double width = layout.objectSize;
    final double height = width * 0.72;
    final Offset center = Offset(
      layout.objectCenterX,
      layout.objectCenterY(object.position, round.config.beltLength),
    );
    final double scale = game._objectScale(object.id);
    final double drawWidth = width * scale;
    final double drawHeight = height * scale;
    final Rect rect = Rect.fromCenter(
      center: center,
      width: drawWidth,
      height: drawHeight,
    );
    final ObjectShape shape = game.presentation.objectShape;
    if (isLead) {
      _drawShape(
        canvas,
        rect.inflate(4),
        shape,
        PlayfieldPaints.leadRing,
        radius: drawHeight * 0.28,
      );
    }
    _drawShape(
      canvas,
      rect,
      shape,
      PlayfieldPaints.fill(object.color),
      radius: drawHeight * 0.28,
    );
    _drawShape(
      canvas,
      Rect.fromCenter(
        center: center,
        width: drawWidth * 0.18,
        height: drawHeight * 0.92,
      ),
      shape == ObjectShape.circle ? ObjectShape.circle : ObjectShape.rounded,
      PlayfieldPaints.shade(object.color),
      radius: 6,
    );
  }

  void _drawShape(
    Canvas canvas,
    Rect rect,
    ObjectShape shape,
    Paint paint, {
    required double radius,
  }) {
    switch (shape) {
      case ObjectShape.circle:
        canvas.drawCircle(rect.center, rect.shortestSide / 2, paint);
      case ObjectShape.diamond:
        final Path path = Path()
          ..moveTo(rect.center.dx, rect.top)
          ..lineTo(rect.right, rect.center.dy)
          ..lineTo(rect.center.dx, rect.bottom)
          ..lineTo(rect.left, rect.center.dy)
          ..close();
        canvas.drawPath(path, paint);
      case ObjectShape.rounded:
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(radius)),
          paint,
        );
    }
  }
}

class _ColorBin extends PositionComponent
    with TapCallbacks, HasGameReference<TanglePlayfield> {
  _ColorBin(this.color) : super(priority: 10, anchor: Anchor.topLeft);

  final ObjectColor color;
  TextPainter? _label;
  double _labelHeight = -1;

  @override
  void onTapDown(TapDownEvent event) {
    game.pressContainer(event.pointerId, color);
  }

  @override
  void onTapUp(TapUpEvent event) {
    game.releasePointer(event.pointerId);
  }

  @override
  void onTapCancel(TapCancelEvent event) {
    game.releasePointer(event.pointerId);
  }

  @override
  void render(Canvas canvas) {
    if (size.x <= 1 || size.y <= 1) {
      return;
    }
    final Radius radius = Radius.circular(size.y * 0.22);
    final RRect body = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.x, size.y),
      radius,
    );
    canvas.drawRRect(body, PlayfieldPaints.fill(color));
    final bool slim = game.presentation.containerLook == ContainerLook.slim;
    final double mouthHeight = slim ? size.y * 0.16 : size.y * 0.28;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(10, 10, size.x - 20, mouthHeight),
        const Radius.circular(12),
      ),
      PlayfieldPaints.mouth,
    );
    if (slim) {
      canvas.drawRRect(body, PlayfieldPaints.slimRim);
    }
    _paintLabel(canvas);
    if (game.binPositive(color)) {
      canvas.drawRRect(body, PlayfieldPaints.positiveFlash);
    } else if (game.binNegative(color)) {
      canvas.drawRRect(body, PlayfieldPaints.negativeFlash);
    }
  }

  void _paintLabel(Canvas canvas) {
    if (_label == null || _labelHeight != size.y) {
      _labelHeight = size.y;
      _label = TextPainter(
        text: TextSpan(
          text: PlayfieldPalette.nameOf(color),
          style: TextStyle(
            color: PlayfieldPalette.label(color),
            fontSize: (size.y * 0.22).clamp(14.0, 22.0),
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    }
    final TextPainter painter = _label!;
    painter.paint(
      canvas,
      Offset((size.x - painter.width) / 2, (size.y - painter.height) / 2),
    );
  }
}

class _FloatingPoints extends Component {
  _FloatingPoints({required String text, required this.x, required this.y})
    : painter = TextPainter(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            color: PlayfieldPalette.cream,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(),
      super(priority: 20);

  final TextPainter painter;
  double x;
  double y;
  double _age = 0;

  static const double _life = 0.45;

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    y -= 36 * dt;
    if (_age >= _life) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    painter.paint(canvas, Offset(x - painter.width / 2, y - painter.height));
  }
}
