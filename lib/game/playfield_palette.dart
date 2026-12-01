import 'package:flutter/painting.dart';

import 'package:tangle/rules/object_color.dart';

/// Playfield colors. Copied from the shell palette so the game does not import it.
///
/// Red, blue, and yellow are the container fills. Coral matches the shell accent
/// and is used only for a missed object.
abstract final class PlayfieldPalette {
  static const Color ink = Color(0xFF1B2430);
  static const Color cream = Color(0xFFF4F1EA);
  static const Color mist = Color(0xFFC5CDD6);
  static const Color coral = Color(0xFFFF6B4A);
  static const Color belt = Color(0xFF243140);
  static const Color beltStripe = Color(0xFF33475C);
  static const Color red = Color(0xFFFF3B30);
  static const Color blue = Color(0xFF2F6BFF);
  static const Color yellow = Color(0xFFFFD60A);
  static const Color redShade = Color(0xFFB71C1C);
  static const Color blueShade = Color(0xFF1A3FBF);
  static const Color yellowShade = Color(0xFFC49000);

  static const Color labelOnRed = cream;
  static const Color labelOnBlue = cream;
  static const Color labelOnYellow = ink;

  static Color fill(ObjectColor color) {
    return switch (color) {
      ObjectColor.red => red,
      ObjectColor.blue => blue,
      ObjectColor.yellow => yellow,
    };
  }

  static Color shade(ObjectColor color) {
    return switch (color) {
      ObjectColor.red => redShade,
      ObjectColor.blue => blueShade,
      ObjectColor.yellow => yellowShade,
    };
  }

  static Color label(ObjectColor color) {
    return switch (color) {
      ObjectColor.red => labelOnRed,
      ObjectColor.blue => labelOnBlue,
      ObjectColor.yellow => labelOnYellow,
    };
  }

  static String nameOf(ObjectColor color) {
    return switch (color) {
      ObjectColor.red => 'RED',
      ObjectColor.blue => 'BLUE',
      ObjectColor.yellow => 'YELLOW',
    };
  }
}

/// Cached paints. Callers must not mutate them.
abstract final class PlayfieldPaints {
  static final Paint belt = Paint()..color = PlayfieldPalette.belt;
  static final Paint stripe = Paint()..color = PlayfieldPalette.beltStripe;
  static final Paint endMark = Paint()..color = PlayfieldPalette.cream;
  static final Paint miss = Paint()..color = const Color(0xCCFF6B4A);
  static final Paint leadRing = Paint()
    ..color = PlayfieldPalette.cream
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;
  static final Paint positiveFlash = Paint()..color = const Color(0x66FFFFFF);
  static final Paint negativeFlash = Paint()..color = const Color(0x99000000);
  static final Paint mouth = Paint()..color = const Color(0x33000000);
  static final Paint slimRim = Paint()
    ..color = PlayfieldPalette.cream
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;

  static final Paint red = Paint()..color = PlayfieldPalette.red;
  static final Paint blue = Paint()..color = PlayfieldPalette.blue;
  static final Paint yellow = Paint()..color = PlayfieldPalette.yellow;
  static final Paint redShade = Paint()..color = PlayfieldPalette.redShade;
  static final Paint blueShade = Paint()..color = PlayfieldPalette.blueShade;
  static final Paint yellowShade = Paint()
    ..color = PlayfieldPalette.yellowShade;

  static Paint fill(ObjectColor color) {
    return switch (color) {
      ObjectColor.red => red,
      ObjectColor.blue => blue,
      ObjectColor.yellow => yellow,
    };
  }

  static Paint shade(ObjectColor color) {
    return switch (color) {
      ObjectColor.red => redShade,
      ObjectColor.blue => blueShade,
      ObjectColor.yellow => yellowShade,
    };
  }
}
