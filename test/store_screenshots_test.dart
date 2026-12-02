import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tangle/game/tangle_playfield.dart';
import 'package:tangle/rules/object_color.dart';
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

    final List<_Shot> shots = <_Shot>[
      _Shot(
        '01_menu',
        'One more round',
        'A short game. Tap Play.',
        'Otra ronda',
        'Un juego corto. Toca Play.',
        (WidgetTester tester) async {
          await _boot(tester);
        },
      ),
      _Shot(
        '02_play',
        'Match the front object',
        'Tap the bin of the same color.',
        'El objeto de delante',
        'Toca el cubo del mismo color.',
        (WidgetTester tester) async {
          await _boot(tester);
          await tester.tap(find.widgetWithText(FilledButton, 'Play'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 600));
          if (find.text('Got it').evaluate().isNotEmpty) {
            await tester.tap(find.text('Got it'));
            await tester.pump();
          }
          for (var i = 0; i < 12; i++) {
            await tester.pump(const Duration(milliseconds: 50));
          }
        },
      ),
      _Shot(
        '03_pause',
        'Pause whenever you want',
        'The belt stays still.',
        'Pausa cuando quieras',
        'La cinta se queda quieta.',
        (WidgetTester tester) async {
          await _boot(tester);
          await tester.tap(find.widgetWithText(FilledButton, 'Play'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 600));
          await tester.tap(find.text('Pause'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
        },
      ),
      _Shot(
        '04_results',
        'Round over',
        'The score stays on this device.',
        'Fin de la ronda',
        'La marca se queda en el dispositivo.',
        (WidgetTester tester) async {
          await _boot(tester);
          await tester.tap(find.widgetWithText(FilledButton, 'Play'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 600));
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
        '05_challenges',
        'Short challenges',
        'Earn coins by finishing them.',
        'Retos cortos',
        'Ganas monedas al cumplirlos.',
        (WidgetTester tester) async {
          await _boot(tester);
          await tester.tap(find.text('Challenges'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 600));
        },
      ),
    ];

    const List<_Canvas> canvases = <_Canvas>[
      _Canvas('iphone69', Size(1320, 2868)),
    ];

    for (final _Shot shot in shots) {
      final ui.Image app = await _captureApp(tester, shot.prepare);
      for (final _Canvas canvas in canvases) {
        await _saveFrame(
          tester,
          size: canvas.size,
          app: app,
          title: shot.enTitle,
          subtitle: shot.enSubtitle,
          path: 'fastlane/screenshots/en-US/${canvas.prefix}_${shot.file}.png',
        );
        await _saveFrame(
          tester,
          size: canvas.size,
          app: app,
          title: shot.esTitle,
          subtitle: shot.esSubtitle,
          path: 'fastlane/screenshots/es-ES/${canvas.prefix}_${shot.file}.png',
        );
      }
      app.dispose();
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}

Future<void> _loadRoboto(WidgetTester tester) async {
  final String? root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) {
    throw StateError('FLUTTER_ROOT is required to render store screenshots');
  }
  final Directory fonts = Directory(
    '$root/bin/cache/artifacts/material_fonts',
  );
  await tester.runAsync(() async {
    for (final String name in <String>[
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
    ]) {
      final Uint8List bytes = File('${fonts.path}/$name').readAsBytesSync();
      // Roboto is the caption and theme family. Ahem is the test binding's
      // default, so button styles that omit a family would otherwise draw
      // squares. Registering Roboto under that name paints real letters.
      await ui.loadFontFromList(bytes, fontFamily: 'Roboto');
      await ui.loadFontFromList(bytes, fontFamily: 'Ahem');
    }
  });
}

ThemeData _storeTheme() {
  final ThemeData base = tangleTheme();
  const String family = 'Roboto';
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
  await tester.pump(const Duration(milliseconds: 50));
}

Future<ui.Image> _captureApp(
  WidgetTester tester,
  Future<void> Function(WidgetTester tester) prepare,
) async {
  const Size logical = Size(402, 874);
  tester.view.physicalSize = logical * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    RepaintBoundary(child: TangleApp(theme: _storeTheme())),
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

class _Shot {
  const _Shot(
    this.file,
    this.enTitle,
    this.enSubtitle,
    this.esTitle,
    this.esSubtitle,
    this.prepare,
  );

  final String file;
  final String enTitle;
  final String enSubtitle;
  final String esTitle;
  final String esSubtitle;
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
