import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tangle/game/tangle_playfield.dart';
import 'package:tangle/rules/object_color.dart';
import 'package:tangle/shell/strings.dart';
import 'package:tangle/shell/tangle_app.dart';
import 'package:tangle/shell/tangle_colors.dart';
import 'package:tangle/shell/tangle_theme.dart';

/// Store frames. Off unless STORE_SCREENSHOTS=1, so `flutter test` stays fast.
///
/// ```bash
/// STORE_SCREENSHOTS=1 flutter test test/store_screenshots_test.dart
/// ```
void main() {
  testWidgets('writes App Store screenshots when asked', (tester) async {
    if (Platform.environment['STORE_SCREENSHOTS'] != '1') {
      return;
    }
    await _loadRoboto(tester);

    const List<_LocaleShots> locales = <_LocaleShots>[
      _LocaleShots(Locale('en'), 'en-US', Strings.english),
      _LocaleShots(Locale('es'), 'es-ES', Strings.spanish),
    ];

    const List<_Canvas> canvases = <_Canvas>[
      _Canvas('iphone69', Size(1320, 2868)),
    ];

    for (final _LocaleShots locale in locales) {
      final Strings s = locale.strings;
      final List<_Shot> shots = <_Shot>[
        _Shot(
          '01_menu',
          s.es ? 'Otra ronda' : 'One more round',
          s.es ? 'Misiones, racha y Jugar.' : 'Missions, a streak, and Play.',
          (WidgetTester tester) async {
            await _boot(tester);
          },
        ),
        _Shot(
          '02_play',
          s.es ? 'El objeto de delante' : 'Match the front object',
          s.es
              ? 'Toca el cubo del mismo color.'
              : 'Tap the bin of the same color.',
          (WidgetTester tester) async {
            await _openPlay(tester, s);
          },
        ),
        _Shot(
          '03_pause',
          s.es ? 'Pausa cuando quieras' : 'Pause whenever you want',
          s.es ? 'Las cintas se quedan quietas.' : 'The belts stay still.',
          (WidgetTester tester) async {
            await _openPlay(tester, s);
            await tester.tap(find.bySemanticsLabel(s.pause));
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 400));
          },
        ),
        _Shot(
          '04_results',
          s.es ? 'Fin de la ronda' : 'Round over',
          s.es ? 'Nivel, monedas y tu récord.' : 'Level, coins, and your best.',
          (WidgetTester tester) async {
            await _openPlay(tester, s);
            final GameWidget<TanglePlayfield> hosted = tester
                .widget<GameWidget<TanglePlayfield>>(
                  find.byType(GameWidget<TanglePlayfield>),
                );
            final TanglePlayfield game = hosted.game!;
            for (var i = 0; i < 3; i++) {
              game.round.spawn(color: ObjectColor.red, position: 0.2);
              game.pressContainer(i + 1, ObjectColor.blue);
            }
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 400));
          },
        ),
        _Shot(
          '05_missions',
          s.es ? 'Misiones del día' : 'Daily missions',
          s.es
              ? 'Cada día hay nuevas. Monedas al cumplirlas.'
              : 'New ones every day. Coins when you finish.',
          (WidgetTester tester) async {
            await _boot(tester);
            await tester.tap(find.text(s.missions));
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 600));
          },
        ),
      ];

      for (final _Shot shot in shots) {
        final ui.Image app = await _captureApp(
          tester,
          locale.locale,
          shot.prepare,
        );
        expect(find.text(s.store), findsNothing);
        expect(find.text(s.doubleCoins), findsNothing);
        for (final _Canvas canvas in canvases) {
          await _saveFrame(
            tester,
            size: canvas.size,
            app: app,
            title: shot.title,
            subtitle: shot.subtitle,
            path:
                'fastlane/screenshots/${locale.folder}/${canvas.prefix}_${shot.file}.png',
          );
        }
        app.dispose();
      }
    }
  }, timeout: const Timeout(Duration(minutes: 4)));
}

Future<void> _openPlay(WidgetTester tester, Strings s) async {
  await _boot(tester);
  await tester.tap(find.text(s.play));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  final Finder gotIt = find.text(s.gotIt);
  if (gotIt.evaluate().isNotEmpty) {
    await tester.tap(gotIt);
    await tester.pump();
  }
  for (var i = 0; i < 16; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _loadRoboto(WidgetTester tester) async {
  final String? root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) {
    throw StateError('FLUTTER_ROOT is required to render store screenshots');
  }
  final Directory fonts = Directory('$root/bin/cache/artifacts/material_fonts');
  await tester.runAsync(() async {
    for (final String name in <String>[
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
      'Roboto-Black.ttf',
    ]) {
      final Uint8List bytes = File('${fonts.path}/$name').readAsBytesSync();
      // Roboto is the caption and theme family. Ahem is the test binding's
      // default, so button styles that omit a family would otherwise draw
      // squares. Registering Roboto under that name paints real letters.
      await ui.loadFontFromList(bytes, fontFamily: 'Roboto');
      await ui.loadFontFromList(bytes, fontFamily: 'Ahem');
    }
    final Uint8List icons = File('${fonts.path}/MaterialIcons-Regular.otf')
        .readAsBytesSync();
    await ui.loadFontFromList(icons, fontFamily: 'MaterialIcons');
  });
}

ThemeData _storeTheme() {
  const String family = 'Roboto';
  final ThemeData base = tangleTheme(fontFamily: family);
  const TextStyle button = TextStyle(
    fontFamily: family,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(fontFamily: family),
    primaryTextTheme: base.primaryTextTheme.apply(fontFamily: family),
    filledButtonTheme: FilledButtonThemeData(
      style: base.filledButtonTheme.style?.copyWith(
        textStyle: const WidgetStatePropertyAll<TextStyle>(button),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: TangleColors.coral,
        textStyle: button,
      ),
    ),
  );
}

Future<void> _boot(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
  // The menu replaces bootstrap with a short route transition.
  await tester.pump(const Duration(milliseconds: 400));
}

Future<ui.Image> _captureApp(
  WidgetTester tester,
  Locale locale,
  Future<void> Function(WidgetTester tester) prepare,
) async {
  const Size logical = Size(402, 874);
  tester.view.physicalSize = logical * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    RepaintBoundary(
      child: TangleApp(theme: _storeTheme(), locale: locale),
    ),
  );
  await prepare(tester);

  final RenderRepaintBoundary boundary = tester
      .renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
  final ui.Image image = (await tester.runAsync(
    () => boundary.toImage(pixelRatio: 3),
  ))!;
  return image;
}

Future<void> _saveFrame(
  WidgetTester tester, {
  required Size size,
  required ui.Image app,
  required String title,
  required String subtitle,
  required String path,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(size: size),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: RepaintBoundary(
            child: _Frame(title: title, subtitle: subtitle, app: app),
          ),
        ),
      ),
    ),
  );
  await tester.pump();

  final RenderRepaintBoundary boundary = tester
      .renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
  final ui.Image image = (await tester.runAsync(
    () => boundary.toImage(pixelRatio: 1),
  ))!;
  final ByteData? data = await tester.runAsync<ByteData?>(
    () => image.toByteData(format: ui.ImageByteFormat.png),
  );
  image.dispose();
  final File file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(data!.buffer.asUint8List());
}

class _LocaleShots {
  const _LocaleShots(this.locale, this.folder, this.strings);

  final Locale locale;
  final String folder;
  final Strings strings;
}

class _Shot {
  const _Shot(this.file, this.title, this.subtitle, this.prepare);

  final String file;
  final String title;
  final String subtitle;
  final Future<void> Function(WidgetTester tester) prepare;
}

class _Canvas {
  const _Canvas(this.prefix, this.size);

  final String prefix;
  final Size size;
}

class _Frame extends StatelessWidget {
  const _Frame({
    required this.title,
    required this.subtitle,
    required this.app,
  });

  final String title;
  final String subtitle;
  final ui.Image app;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: TangleColors.ink,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(72, 88, 72, 72),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'TANGLE',
              style: TextStyle(
                color: TangleColors.coral,
                fontFamily: 'Roboto',
                fontSize: 36,
                fontWeight: FontWeight.w800,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                color: TangleColors.cream,
                fontFamily: 'Roboto',
                fontSize: 80,
                fontWeight: FontWeight.w800,
                height: 1.02,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              subtitle,
              style: const TextStyle(
                color: TangleColors.mist,
                fontFamily: 'Roboto',
                fontSize: 40,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(48),
                  border: Border.all(color: TangleColors.coral, width: 4),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(44),
                  child: ColoredBox(
                    color: TangleColors.ink,
                    child: RawImage(
                      image: app,
                      fit: BoxFit.contain,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
