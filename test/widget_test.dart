import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yarn/main.dart';
import 'package:yarn/ui/home/widgets/home_screen.dart';
import 'package:yarn/ui/post/widgets/post_details_screen.dart';
import 'package:yarn/ui/profile/widgets/profile_screen.dart';
import 'package:yarn/ui/post/widgets/comments.dart';
import 'package:yarn/ui/post/widgets/post_card.dart';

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

  testWidgets('tapping a home post opens that post', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(const YarnApp());
    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kofi'));
    await tester.pumpAndSettle();

    final details = find.byType(PostDetailsScreen);
    expect(details, findsOneWidget);
    expect(
      find.descendant(of: details, matching: find.text('Kofi')),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Photo 1 of 3'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Photo 2 of 3'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(details, findsNothing);
    // Home keeps the feed that was open.
    expect(find.text('Kofi'), findsOneWidget);
  });

  testWidgets('tapping a profile post opens it and returns', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(const YarnApp());
    await openProfile(tester);
    await tester.tap(find.text('Nilesh'));
    await tester.pumpAndSettle();
    expect(find.byType(PostDetailsScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  Finder inFirstCard(Finder finder) =>
      find.descendant(of: find.byType(PostCard).first, matching: finder);

  testWidgets('tapping react toggles a heart without opening the post', (
    tester,
  ) async {
    usePhone(tester);
    await tester.pumpWidget(const YarnApp());
    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();

    await tester.tap(inFirstCard(find.text('96')));
    await tester.pumpAndSettle();
    expect(find.byType(PostDetailsScreen), findsNothing);
    expect(inFirstCard(find.text('❤️')), findsOneWidget);

    await tester.tap(inFirstCard(find.text('97')));
    await tester.pumpAndSettle();
    expect(inFirstCard(find.text('❤️')), findsNothing);
    expect(inFirstCard(find.text('96')), findsOneWidget);
  });

  testWidgets('long-press picks a reaction, shared with details', (
    tester,
  ) async {
    usePhone(tester);
    await tester.pumpWidget(const YarnApp());
    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();

    await tester.longPress(inFirstCard(find.text('96')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('🔥'));
    await tester.pumpAndSettle();
    expect(inFirstCard(find.text('🔥')), findsOneWidget);
    expect(inFirstCard(find.text('97')), findsOneWidget);

    await tester.tap(find.text('Kofi'));
    await tester.pumpAndSettle();
    final details = find.byType(PostDetailsScreen);
    expect(
      find.descendant(of: details, matching: find.text('🔥')),
      findsOneWidget,
    );
  });

  testWidgets('comment button opens the box and a comment is added', (
    tester,
  ) async {
    usePhone(tester);
    await tester.pumpWidget(const YarnApp());
    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();
    await tester.tap(inFirstCard(find.text('2')));
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode!.hasFocus, isTrue);
    expect(find.text('That light!').hitTestable(), findsOneWidget);

    // Blank comments cannot be sent.
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    await tester.tap(find.byTooltip('Send comment'));
    await tester.pumpAndSettle();
    expect(find.byType(CommentTile), findsNWidgets(2));

    await tester.enterText(find.byType(TextField), 'Next time invite me');
    await tester.pump();
    await tester.tap(find.byTooltip('Send comment'));
    await tester.pumpAndSettle();
    expect(find.text('Next time invite me').hitTestable(), findsOneWidget);
    expect(field.controller!.text, isEmpty);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(inFirstCard(find.text('3')), findsOneWidget);
  });

  testWidgets('save toggles and share sends the post text', (tester) async {
    usePhone(tester);
    final shared = <MethodCall>[];
    const channel = MethodChannel('dev.fluttercommunity.plus/share');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      shared.add(call);
      return 'done';
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(const YarnApp());
    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();

    await tester.tap(inFirstCard(find.byTooltip('Save')));
    await tester.pumpAndSettle();
    expect(inFirstCard(find.byTooltip('Remove from saved')), findsOneWidget);

    await tester.tap(inFirstCard(find.byTooltip('Share')));
    await tester.pumpAndSettle();
    expect(shared.single.arguments.toString(), contains('Golden hour laps'));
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

      await tester.tap(find.byType(PostCard).hitTestable().last);
      await tester.pumpAndSettle();
      expect(find.byType(PostDetailsScreen), findsOneWidget);
    });
  }
}
