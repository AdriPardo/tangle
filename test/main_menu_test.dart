import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tangle/core/product_info.dart';
import 'package:tangle/shell/main_menu_screen.dart';
import 'package:tangle/shell/tangle_app.dart';
import 'package:tangle/shell/tangle_theme.dart';

void main() {
  Future<void> usePortraitSurface(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('main menu shows TANGLE, the tagline, and Play', (tester) async {
    await usePortraitSurface(tester);
    await tester.pumpWidget(
      MaterialApp(theme: tangleTheme(), home: const MainMenuScreen()),
    );

    expect(find.text(ProductInfo.name), findsOneWidget);
    expect(find.text(ProductInfo.tagline), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Play'), findsOneWidget);
  });

  testWidgets('bootstrap opens the menu and Play reaches the round', (
    tester,
  ) async {
    await usePortraitSurface(tester);
    await tester.pumpWidget(const TangleApp());
    await tester.pump();
    await tester.pump();

    expect(find.text(ProductInfo.name), findsOneWidget);
    expect(find.text(ProductInfo.tagline), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Play'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.widgetWithText(FilledButton, 'Menu'), findsOneWidget);
    expect(find.text('Score'), findsOneWidget);
    expect(find.text('Lives'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Menu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text(ProductInfo.name), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Play'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Menu'), findsNothing);
  });
}
