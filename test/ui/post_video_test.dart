import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:yarn/main.dart';
import 'package:yarn/ui/post/widgets/post_details_screen.dart';
import 'package:yarn/ui/post/widgets/post_video.dart';
import 'package:yarn/ui/post/widgets/video_screen.dart';

import 'fake_video_platform.dart';

void main() {
  late FakeVideoPlatform platform;

  setUp(() => VideoPlayerPlatform.instance = platform = FakeVideoPlatform());

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const YarnApp());
  }

  Future<void> scrollFeed(WidgetTester tester, double by) async {
    await tester.drag(find.byType(ListView).first, Offset(0, by));
    await tester.pumpAndSettle();
  }

  testWidgets('plays muted on screen and pauses when scrolled away', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.pumpAndSettle();
    expect(platform.playing, isEmpty);

    await scrollFeed(tester, -450);
    expect(platform.volumes[platform.current], 0);

    await tester.tap(find.byTooltip('Turn sound on'));
    await tester.pumpAndSettle();
    expect(platform.volumes[platform.current], 1);
    expect(find.byType(PostDetailsScreen), findsNothing);

    await scrollFeed(tester, 450);
    expect(platform.playing, isEmpty);
  });

  testWidgets('carries on through details and full screen', (tester) async {
    await pumpApp(tester);
    await scrollFeed(tester, -450);
    final inFeed = platform.current;
    platform.positions[inFeed] = const Duration(seconds: 5);
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.byType(PostVideo).first);
    await tester.pumpAndSettle();
    expect(find.byType(PostDetailsScreen), findsOneWidget);
    final inDetails = platform.current;
    expect(inDetails, isNot(inFeed));
    expect(platform.positions[inDetails], const Duration(seconds: 5));

    await tester.tap(find.bySemanticsLabel('Pause video'));
    await tester.pumpAndSettle();
    expect(platform.playing, isEmpty);

    // Seeking while paused sticks.
    await tester.tap(find.byType(Slider));
    await tester.pumpAndSettle();
    final sought = platform.positions[inDetails]!;
    expect(sought.inSeconds, closeTo(8, 1));

    await tester.tap(find.byTooltip('Full screen'));
    await tester.pumpAndSettle();
    expect(platform.positions[platform.current], sought);

    await tester.tap(find.byTooltip('Exit full screen'));
    await tester.pumpAndSettle();
    expect(find.byType(VideoScreen), findsNothing);
    // Closing a player finishes outside the test's fake time.
    await tester.runAsync(() => Future<void>.delayed(.zero));
    await tester.pumpAndSettle();
    // It was paused here.
    expect(platform.playing, isEmpty);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(.zero));
    await tester.pumpAndSettle();
    expect(platform.current, inFeed);
    expect(platform.positions[inFeed], sought);
  });

  testWidgets('does not start by itself with reduced motion', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpApp(tester);
    await scrollFeed(tester, -450);
    expect(platform.playing, isEmpty);

    await tester.tap(find.byType(PostVideo).first);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Play video'));
    await tester.pumpAndSettle();
    expect(platform.playing, hasLength(1));
  });

  testWidgets('shows the cover where video is unsupported', (tester) async {
    VideoPlayerPlatform.instance = _Unsupported();
    await pumpApp(tester);
    await scrollFeed(tester, -450);
    expect(find.text("Can't play this video"), findsOneWidget);
  });
}

class _Unsupported extends VideoPlayerPlatform {}
