import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:yarn/main.dart';
import 'package:yarn/ui/post/widgets/post_details_screen.dart';
import 'package:yarn/ui/post/widgets/post_video.dart';
import 'package:yarn/ui/post/widgets/video_screen.dart';

class _FakePlatform extends VideoPlayerPlatform {
  final playing = <int>{};
  final positions = <int, Duration>{};
  final volumes = <int, double>{};
  var _nextId = 0;

  /// The one video that is playing.
  int get current => playing.single;

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    positions[_nextId] = .zero;
    return _nextId++;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => Stream.value(
    VideoEvent(
      eventType: .initialized,
      duration: const Duration(seconds: 16),
      size: const Size(1280, 720),
    ),
  );

  @override
  Future<void> play(int playerId) async => playing.add(playerId);

  @override
  Future<void> pause(int playerId) async => playing.remove(playerId);

  @override
  Future<void> dispose(int playerId) async => playing.remove(playerId);

  @override
  Future<void> seekTo(int playerId, Duration position) async =>
      positions[playerId] = position;

  @override
  Future<Duration> getPosition(int playerId) async => positions[playerId]!;

  @override
  Future<void> setVolume(int playerId, double volume) async =>
      volumes[playerId] = volume;

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}

  @override
  Future<void> setPreventsDisplaySleepDuringVideoPlayback(
    int playerId,
    bool prevents,
  ) async {}

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const SizedBox.expand();
}

void main() {
  late _FakePlatform platform;

  setUp(() => VideoPlayerPlatform.instance = platform = _FakePlatform());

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

    await tester.tap(find.byType(PostVideo));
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

    await tester.tap(find.byType(PostVideo));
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
