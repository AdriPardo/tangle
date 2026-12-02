import 'package:flutter/painting.dart';

import 'package:tangle/game/playfield_palette.dart';
import 'package:tangle/progression/cosmetics.dart';

/// How an object is drawn. The hit rules do not read this.
enum ObjectShape { rounded, circle, diamond, hexagon, star }

/// Extra marks on the belt. The conveyor motion itself stays.
enum BackgroundMotif { plain, stripes, dots }

/// Container decoration. The frame size stays the layout's frame.
enum ContainerLook { classic, slim }

/// Colors and shapes for one round. Sorting colors never change with a theme.
class Presentation {
  const Presentation({
    required this.background,
    required this.backgroundBottom,
    required this.belt,
    required this.beltStripe,
    required this.rail,
    required this.motif,
    required this.objectShape,
    required this.backgroundMotif,
    required this.containerLook,
  });

  static const Presentation classic = Presentation(
    background: PlayfieldPalette.ink,
    backgroundBottom: PlayfieldPalette.inkDeep,
    belt: PlayfieldPalette.belt,
    beltStripe: PlayfieldPalette.beltStripe,
    rail: PlayfieldPalette.rail,
    motif: PlayfieldPalette.mist,
    objectShape: ObjectShape.rounded,
    backgroundMotif: BackgroundMotif.plain,
    containerLook: ContainerLook.classic,
  );

  final Color background;
  final Color backgroundBottom;
  final Color belt;
  final Color beltStripe;
  final Color rail;
  final Color motif;
  final ObjectShape objectShape;
  final BackgroundMotif backgroundMotif;
  final ContainerLook containerLook;
}

/// Field and belt colors of one theme. Shared with the shell for previews.
class ThemeColors {
  const ThemeColors(
    this.background,
    this.backgroundBottom,
    this.belt,
    this.beltStripe,
    this.rail,
  );

  final Color background;
  final Color backgroundBottom;
  final Color belt;
  final Color beltStripe;
  final Color rail;
}

const Map<String, ThemeColors> themeColors = <String, ThemeColors>{
  CosmeticIds.themeInk: ThemeColors(
    PlayfieldPalette.ink,
    PlayfieldPalette.inkDeep,
    PlayfieldPalette.belt,
    PlayfieldPalette.beltStripe,
    PlayfieldPalette.rail,
  ),
  CosmeticIds.themeTide: ThemeColors(
    Color(0xFF0E3140),
    Color(0xFF071A24),
    Color(0xFF16485A),
    Color(0xFF1E5C72),
    Color(0xFF2B7A93),
  ),
  CosmeticIds.themeEmber: ThemeColors(
    Color(0xFF3A1622),
    Color(0xFF1C0910),
    Color(0xFF52202E),
    Color(0xFF6A2C3C),
    Color(0xFF8A3B4F),
  ),
  CosmeticIds.themeNoir: ThemeColors(
    Color(0xFF1C1C22),
    Color(0xFF0A0A0D),
    Color(0xFF2A2A33),
    Color(0xFF383844),
    Color(0xFF50505F),
  ),
  CosmeticIds.themeLagoon: ThemeColors(
    Color(0xFF07403B),
    Color(0xFF032420),
    Color(0xFF0E5650),
    Color(0xFF137067),
    Color(0xFF1C9186),
  ),
  CosmeticIds.themeSolar: ThemeColors(
    Color(0xFF3D2A12),
    Color(0xFF1E1407),
    Color(0xFF55391A),
    Color(0xFF6E4B24),
    Color(0xFF946533),
  ),
  CosmeticIds.themeCandy: ThemeColors(
    Color(0xFF4A1E5C),
    Color(0xFF250C33),
    Color(0xFF632B7A),
    Color(0xFF7A3796),
    Color(0xFFA04CC2),
  ),
  CosmeticIds.themeNeon: ThemeColors(
    Color(0xFF0A0F2E),
    Color(0xFF02030F),
    Color(0xFF111A4A),
    Color(0xFF1B2A6E),
    Color(0xFF00E5FF),
  ),
};

/// Maps saved cosmetic ids onto draw data. Unknown ids use the classic look.
Presentation resolvePresentation({
  required String themeId,
  required String objectSkinId,
  required String containerId,
  required String backgroundId,
}) {
  final ThemeColors theme =
      themeColors[themeId] ?? themeColors[CosmeticIds.themeInk]!;
  return Presentation(
    background: theme.background,
    backgroundBottom: theme.backgroundBottom,
    belt: theme.belt,
    beltStripe: theme.beltStripe,
    rail: theme.rail,
    motif: const Color(0x66FFFFFF),
    objectShape: switch (objectSkinId) {
      CosmeticIds.skinRound => ObjectShape.circle,
      CosmeticIds.skinDiamond => ObjectShape.diamond,
      CosmeticIds.skinHexagon => ObjectShape.hexagon,
      CosmeticIds.skinStar => ObjectShape.star,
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
      rail = Paint()..color = presentation.rail,
      motif = Paint()..color = presentation.motif;

  final Presentation presentation;
  final Paint belt;
  final Paint stripe;
  final Paint rail;
  final Paint motif;
}
