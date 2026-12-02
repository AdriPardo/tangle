import 'package:material_ui/material_ui.dart';

import 'package:tangle/shell/tangle_colors.dart';

/// Dark ink theme with one coral primary action.
ThemeData tangleTheme() {
  final ColorScheme scheme =
      ColorScheme.fromSeed(
        seedColor: TangleColors.coral,
        brightness: Brightness.dark,
      ).copyWith(
        primary: TangleColors.coral,
        onPrimary: TangleColors.ink,
        surface: TangleColors.ink,
        onSurface: TangleColors.cream,
      );

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: TangleColors.ink,
    splashColor: const Color(0x1FF4F1EA),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: TangleColors.coral,
      selectionColor: Color(0x66FF6B4A),
      selectionHandleColor: TangleColors.coral,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: TangleColors.coral,
        foregroundColor: TangleColors.ink,
        disabledBackgroundColor: const Color(0x66FF6B4A),
        disabledForegroundColor: TangleColors.ink,
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    ),
  );
}
