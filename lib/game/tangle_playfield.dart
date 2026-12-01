import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'package:tangle/game/playfield_layout.dart';
import 'package:tangle/game/playfield_palette.dart';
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
  TanglePlayfield({Round? round}) : this._(round ?? Round());

  TanglePlayfield._(this.round)
    : hud = ValueNotifier<RoundSnapshot>(
        RoundSnapshot(
          score: round.score,
          lives: round.lives,
          startingLives: round.config.startingLives,
          isGameOver: round.isGameOver,
        ),
      );

  final Round round;

  /// Score, lives, and game over. The shell listens. The screen disposes it.
  final ValueNotifier<RoundSnapshot> hud;

  static const double _maxFrameStep = 0.1;
  static const double _feedbackSeconds = 0.32;

  final TapGuard _taps = TapGuard();
  final Map<ObjectColor, double> _positiveUntil = <ObjectColor, double>{};
  final Map<ObjectColor, double> _negativeUntil = <ObjectColor, double>{};

  PlayfieldLayout? _layout;
  double _layoutW = double.nan;
  double _layoutH = double.nan;
  double _clock = 0;
  double _missUntil = 0;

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

  bool binPositive(ObjectColor color) => _clock < (_positiveUntil[color] ?? 0);

  bool binNegative(ObjectColor color) => _clock < (_negativeUntil[color] ?? 0);

  @override
  Color backgroundColor() => PlayfieldPalette.ink;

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
    final double step = dt > _maxFrameStep ? _maxFrameStep : dt;
    if (step > 0) {
      _clock += step;
      if (!round.isGameOver) {
        final int livesBefore = round.lives;
        round.tick(step);
        if (round.lives != livesBefore) {
          _missUntil = _clock + _feedbackSeconds;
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
    if (!_taps.accept(pointerId) || round.isGameOver) {
      return;
    }
    final ClassificationResult result = round.classify(color);
    if (result.verdict == ClassificationVerdict.correct) {
      _flash(color, positive: true);
      _floatPoints(result.pointsAwarded, color);
    } else if (result.verdict == ClassificationVerdict.wrong) {
      _flash(color, positive: false);
    }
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
    if (!hasLayout || points <= 0) {
      return;
    }
    final BinFrame frame = layout.binFrame(color.index);
    world.add(
      _FloatingPoints(
        text: '+$points',
        x: frame.left + frame.width / 2,
        y: frame.top - 4,
      ),
    );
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
    final RoundSnapshot next = RoundSnapshot(
      score: round.score,
      lives: round.lives,
      startingLives: round.config.startingLives,
      isGameOver: round.isGameOver,
    );
    if (next == hud.value) {
      return;
    }
    hud.value = next;
  }
}

class _Conveyor extends Component with HasGameReference<TanglePlayfield> {
  _Conveyor() : super(priority: 0);

  static const double _period = 28;
  double _offset = 0;

  @override
  void update(double dt) {
    if (game.round.isGameOver) {
      return;
    }
    final double pixelsPerSecond =
        game.layout.objectTravel * game.round.config.beltSpeed;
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
    canvas.drawRRect(belt, PlayfieldPaints.belt);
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
        PlayfieldPaints.stripe,
      );
    }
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
    final RRect body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: width, height: height),
      Radius.circular(height * 0.28),
    );
    if (isLead) {
      canvas.drawRRect(body.inflate(4), PlayfieldPaints.leadRing);
    }
    canvas.drawRRect(body, PlayfieldPaints.fill(object.color));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: width * 0.18,
          height: height * 0.92,
        ),
        const Radius.circular(6),
      ),
      PlayfieldPaints.shade(object.color),
    );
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
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(10, 10, size.x - 20, size.y * 0.28),
        const Radius.circular(12),
      ),
      PlayfieldPaints.mouth,
    );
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
