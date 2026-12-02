import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tangle/core/release_flags.dart';
import 'package:tangle/rules/round_snapshot.dart';
import 'package:tangle/shell/play_hud.dart';
import 'package:tangle/shell/tangle_app.dart';

void main() {
  Future<void> usePortraitSurface(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> openRoute(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  Future<void> goBack(WidgetTester tester) async {
    await tester.pageBack();
    await tester.pumpAndSettle();
  }

  testWidgets('hud shows the combo once it is greater than 1', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PlayHud(
            snapshot: const RoundSnapshot(
              score: 60,
              lives: 3,
              startingLives: 3,
              isGameOver: false,
              combo: 6,
              multiplier: 2,
            ),
            bestScore: 40,
            onPause: () {},
          ),
        ),
      ),
    );

    expect(find.text('Combo 6'), findsOneWidget);
    expect(find.text('x2'), findsOneWidget);
    expect(find.text('Best 40'), findsOneWidget);
    expect(find.text('Score'), findsOneWidget);
    expect(find.text('60'), findsOneWidget);
  });

  testWidgets('menu reaches meta screens, daily claim, pause, and the hint', (
    tester,
  ) async {
    await usePortraitSurface(tester);
    await tester.pumpWidget(const TangleApp());
    await tester.pump();
    await tester.pump();

    expect(find.text('Claim'), findsOneWidget);
    await tester.tap(find.text('Claim'));
    await tester.pump();
    expect(find.text('Daily reward claimed'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Play'), findsOneWidget);

    await openRoute(tester, 'Challenges');
    expect(find.text('Reach 50 points'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Reach a combo of 20'), 400);
    expect(find.text('Reach a combo of 20'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Sort 100 objects'), 400);
    expect(find.text('Sort 100 objects'), findsOneWidget);
    await goBack(tester);

    await openRoute(tester, 'Shop');
    expect(find.text('Tide'), findsOneWidget);
    expect(find.text('Buy 40'), findsOneWidget);
    if (ReleaseFlags.realMoneyAndAds) {
      await tester.scrollUntilVisible(
        find.textContaining('The store is not connected'),
        400,
      );
      expect(find.textContaining('The store is not connected'), findsOneWidget);
      expect(find.text('Remove ads · 3.99 EUR'), findsOneWidget);
    } else {
      expect(find.textContaining('The store is not connected'), findsNothing);
      expect(find.textContaining('EUR'), findsNothing);
      expect(find.textContaining('Remove ads'), findsNothing);
    }
    await goBack(tester);

    await openRoute(tester, 'Collection');
    expect(find.text('Ink'), findsOneWidget);
    expect(find.text('Selected'), findsWidgets);
    await goBack(tester);

    await openRoute(tester, 'Settings');
    expect(find.text('Music'), findsOneWidget);
    expect(find.text('Effects'), findsOneWidget);
    if (ReleaseFlags.realMoneyAndAds) {
      expect(find.textContaining('Interstitials'), findsOneWidget);
      expect(find.textContaining('adsRemoved'), findsOneWidget);
    } else {
      expect(find.textContaining('Interstitial'), findsNothing);
      expect(find.textContaining('adsRemoved'), findsNothing);
      expect(find.textContaining('purchase'), findsNothing);
    }
    await goBack(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Play'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('Got it'), findsOneWidget);
    expect(find.text('Best 0'), findsOneWidget);

    await tester.tap(find.text('Got it'));
    await tester.pump();
    expect(find.text('Got it'), findsNothing);

    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(find.text('Resume'), findsOneWidget);
    expect(find.text('The belt is frozen.'), findsOneWidget);

    await tester.tap(find.text('Resume'));
    await tester.pump();
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('Resume'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Menu'), findsOneWidget);
  });
}
