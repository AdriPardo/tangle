import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/painting.dart';

import 'package:tangle/core/product_info.dart';

/// Static portrait playfield. Phase 1 replaces this with the conveyor.
///
/// The ink and cream values match the shell palette. They are copied here so
/// the playfield does not import the menu layer.
class GameplayPlaceholderGame extends FlameGame {
  /// English label drawn on the playfield. Not a Flutter widget.
  static const String phaseLabel = 'Gameplay arrives in Phase 1.';

  static const Color _ink = Color(0xFF1B2430);
  static const Color _cream = Color(0xFFF4F1EA);

  TextComponent? _label;

  @override
  Color backgroundColor() => _ink;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final TextComponent label = TextComponent(
      text: phaseLabel,
      anchor: Anchor.center,
      textRenderer: _rendererFor(size),
    );
    _label = label;
    add(label);
    _placeLabel();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _placeLabel();
  }

  void _placeLabel() {
    final TextComponent? label = _label;
    if (label == null) {
      return;
    }
    label.textRenderer = _rendererFor(size);
    label.position = size / 2;
  }

  TextPaint _rendererFor(Vector2 size) {
    final double width = size.x <= 0
        ? ProductInfo.referenceWidth.toDouble()
        : size.x;
    final double fontSize = (width * 0.052).clamp(18.0, 34.0);
    return TextPaint(
      style: TextStyle(
        color: _cream,
        fontSize: fontSize,
        fontWeight: FontWeight.w500,
        height: 1.3,
      ),
    );
  }
}
