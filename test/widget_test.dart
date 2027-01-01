import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yarn/main.dart';
import 'package:yarn/screens/home_screen.dart';
import 'package:yarn/screens/profile_screen.dart';

void main() {
  setUpAll(() async {
    // Real glyph widths; the default test font is far wider.
    final loader = FontLoader('Figtree')
      ..addFont(rootBundle.load('assets/fonts/Figtree.ttf'));
    await loader.load();
  });

  void usePhone(WidgetTester tester, {double width = 393, double scale = 1}) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 852);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
  }

  Future<void> openProfile(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Your profile'));
    await tester.pumpAndSettle();
  }

  testWidgets('home shows the discover feed', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(const YarnApp());

    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Your Story'), findsOneWidget);
    expect(find.text('Nilesh'), findsOneWidget);
    expect(find.byTooltip('Create post'), findsOneWidget);
  });

  testWidgets('following tab swaps the feed', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(const YarnApp());

    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();
    expect(find.text('Kofi'), findsOneWidget);
    expect(find.text('Nilesh'), findsNothing);

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(find.text('Nilesh'), findsOneWidget);
  });

  testWidgets('avatar opens the profile and back returns', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(const YarnApp());
    await openProfile(tester);

    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('Darlene Beats'), findsOneWidget);
    expect(find.text('160k'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('mention tab swaps the profile posts', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(const YarnApp());
    await openProfile(tester);
    expect(find.text('Nilesh'), findsOneWidget);

    await tester.tap(find.text('Mention'));
    await tester.pumpAndSettle();
    expect(find.text('Tom'), findsOneWidget);
    expect(find.text('Nilesh'), findsNothing);
  });

  for (final (width, scale) in [(320.0, 1.0), (320.0, 1.5), (393.0, 1.5)]) {
    // Overflow is reported as an exception, which fails the test.
    testWidgets('fits ${width}pt wide at ${scale}x text', (tester) async {
      usePhone(tester, width: width, scale: scale);
      await tester.pumpWidget(const YarnApp());
      await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, 2000));
      await tester.pumpAndSettle();

      await openProfile(tester);
      await tester.drag(
        find.byType(ListView).hitTestable().first,
        const Offset(0, -900),
      );
      await tester.pumpAndSettle();
    });
  }
}
