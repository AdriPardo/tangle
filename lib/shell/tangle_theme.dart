import 'package:material_ui/material_ui.dart';

import 'package:tangle/shell/tangle_colors.dart';

/// Night theme with chunky, rounded type.
ThemeData tangleTheme({String? fontFamily}) {
  final ColorScheme scheme =
      ColorScheme.fromSeed(
        seedColor: TangleColors.sun,
        brightness: Brightness.dark,
      ).copyWith(
        primary: TangleColors.sun,
        onPrimary: TangleColors.ink,
        secondary: TangleColors.mint,
        surface: TangleColors.ink,
        onSurface: TangleColors.cream,
      );

  return ThemeData(
    colorScheme: scheme,
    fontFamily: fontFamily,
    scaffoldBackgroundColor: TangleColors.ink,
    splashColor: const Color(0x1FFFF8EC),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: TangleColors.sun,
      selectionColor: Color(0x66FFC93C),
      selectionHandleColor: TangleColors.sun,
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: TangleColors.sun,
      thumbColor: TangleColors.sun,
      inactiveTrackColor: TangleColors.surfaceHigh,
      trackHeight: 8,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? TangleColors.ink
            : TangleColors.mist,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? TangleColors.sun
            : TangleColors.surfaceHigh,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: TangleColors.sun,
        foregroundColor: TangleColors.ink,
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
    ),
  );
}
