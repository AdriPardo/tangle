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
    // Dialogs, toasts, text actions and tabs match the night cards instead of
    // the stock Material look.
    dialogTheme: DialogThemeData(
      backgroundColor: TangleColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: const BorderSide(color: TangleColors.stroke, width: 1.5),
      ),
      titleTextStyle: TextStyle(
        fontFamily: fontFamily,
        color: TangleColors.cream,
        fontSize: 22,
        fontWeight: FontWeight.w900,
      ),
      contentTextStyle: TextStyle(
        fontFamily: fontFamily,
        color: TangleColors.mist,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      backgroundColor: TangleColors.surfaceHigh,
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: TangleColors.stroke, width: 1.5),
      ),
      contentTextStyle: TextStyle(
        fontFamily: fontFamily,
        color: TangleColors.cream,
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: TangleColors.sun,
        minimumSize: const Size(48, 48),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      indicatorColor: TangleColors.sun,
      indicatorSize: TabBarIndicatorSize.label,
      labelColor: TangleColors.cream,
      unselectedLabelColor: TangleColors.mist,
      dividerColor: Colors.transparent,
      overlayColor: WidgetStateProperty.all(const Color(0x14FFF8EC)),
      labelStyle: TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w900,
      ),
      unselectedLabelStyle: TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: TangleColors.sun,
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
