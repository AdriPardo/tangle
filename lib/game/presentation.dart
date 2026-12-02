import 'package:flutter/painting.dart';

import 'package:tangle/game/playfield_palette.dart';
import 'package:tangle/progression/cosmetics.dart';

/// How an object is drawn. The hit rules do not read this.
enum ObjectShape { rounded, circle, diamond }

/// Extra marks on the belt. The conveyor motion itself stays.
enum BackgroundMotif { plain, stripes, dots }

/// Container decoration. The frame size stays the layout's frame.
enum ContainerLook { classic, slim }

/// Colors and shapes for one round. Sorting colors stay red, blue, and yellow.
class Presentation {
  const Presentation({
    required this.background,
    required this.belt,
    required this.beltStripe,
    required this.motif,
    required this.objectShape,
    required this.backgroundMotif,
    required this.containerLook,
  });

  static const Presentation classic = Presentation(
    background: PlayfieldPalette.ink,
    belt: PlayfieldPalette.belt,
    beltStripe: PlayfieldPalette.beltStripe,
    motif: PlayfieldPalette.mist,
    objectShape: ObjectShape.rounded,
    backgroundMotif: BackgroundMotif.plain,
    containerLook: ContainerLook.classic,
  );

  final Color background;
  final Color belt;
  final Color beltStripe;
  final Color motif;
  final ObjectShape objectShape;
  final BackgroundMotif backgroundMotif;
  final ContainerLook containerLook;
}

class _ThemeColors {
  const _ThemeColors(this.background, this.belt, this.beltStripe);
  final Color background;
  final Color belt;
  final Color beltStripe;
}

const Map<String, _ThemeColors> _themes = <String, _ThemeColors>{
  CosmeticIds.themeInk: _ThemeColors(
    PlayfieldPalette.ink,
    PlayfieldPalette.belt,
    PlayfieldPalette.beltStripe,
  ),
  CosmeticIds.themeTide: _ThemeColors(
    Color(0xFF10242B),
    Color(0xFF1A3A44),
    Color(0xFF24505C),
  ),
  CosmeticIds.themeEmber: _ThemeColors(
    Color(0xFF2A1614),
    Color(0xFF3D2420),
    Color(0xFF5A332C),
  ),
  CosmeticIds.themeNoir: _ThemeColors(
    Color(0xFF141414),
    Color(0xFF222222),
    Color(0xFF333333),
  ),
  CosmeticIds.themeLagoon: _ThemeColors(
    Color(0xFF062E2B),
    Color(0xFF0E4440),
    Color(0xFF14635C),
  ),
  CosmeticIds.themeSolar: _ThemeColors(
    Color(0xFF2C2416),
    Color(0xFF3E3422),
    Color(0xFF5C4C30),
  ),
};

/// Maps saved cosmetic ids onto draw data. Unknown ids use the classic look.
Presentation resolvePresentation({
  required String themeId,
  required String objectSkinId,
  required String containerId,
  required String backgroundId,
}) {
  final _ThemeColors theme = _themes[themeId] ?? _themes[CosmeticIds.themeInk]!;
  return Presentation(
    background: theme.background,
    belt: theme.belt,
    beltStripe: theme.beltStripe,
    motif: const Color(0xFFC5CDD6),
    objectShape: switch (objectSkinId) {
      CosmeticIds.skinRound => ObjectShape.circle,
      CosmeticIds.skinDiamond => ObjectShape.diamond,
      _ => ObjectShape.rounded,
    },
    backgroundMotif: switch (backgroundId) {
      CosmeticIds.backgroundStripe => BackgroundMotif.stripes,
      CosmeticIds.backgroundDots => BackgroundMotif.dots,
      _ => BackgroundMotif.plain,
    },
    containerLook: containerId == CosmeticIds.containerSlim
        ? ContainerLook.slim
        : ContainerLook.classic,
  );
}

/// Paints built once per presentation so the frame loop does not allocate them.
class PlayfieldStyle {
  PlayfieldStyle(this.presentation)
    : belt = Paint()..color = presentation.belt,
      stripe = Paint()..color = presentation.beltStripe,
      motif = Paint()..color = presentation.motif;

  final Presentation presentation;
  final Paint belt;
  final Paint stripe;
  final Paint motif;
}
