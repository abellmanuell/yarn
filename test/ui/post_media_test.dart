import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:yarn/domain/models/media.dart';
import 'package:yarn/main.dart';
import 'package:yarn/ui/post/widgets/photo_fan.dart';
import 'package:yarn/ui/post/widgets/post_details_screen.dart';
import 'package:yarn/ui/post/widgets/post_media.dart';

import 'fake_video_platform.dart';

void main() {
  const photo = Photo('assets/images/skater.jpg');

  Future<void> pumpPhotos(WidgetTester tester, int count) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: .topCenter,
          child: SizedBox(
            width: 370,
            child: PostMedia(List.filled(count, photo), onIndexChanged: (_) {}),
          ),
        ),
      ),
    ),
  );

  testWidgets('photo layouts suit the count', (tester) async {
    await pumpPhotos(tester, 0);
    expect(find.byType(Image), findsNothing);

    await pumpPhotos(tester, 1);
    expect(find.byType(PhotoFan), findsNothing);
    expect(tester.getSize(find.byType(Image)), const Size.square(334));

    await pumpPhotos(tester, 2);
    final [left, right] = [
      for (final i in [0, 1]) tester.getCenter(find.byType(Image).at(i)).dx,
    ];
    final middle = tester.getCenter(find.byType(PhotoFan)).dx;
    expect(middle - left, closeTo(right - middle, 0.01));

    await pumpPhotos(tester, 3);
    expect(find.byType(Image), findsNWidgets(3));
    expect(find.textContaining('+'), findsNothing);

    await pumpPhotos(tester, 5);
    expect(find.byType(Image), findsNWidgets(3));
    expect(find.text('+2'), findsOneWidget);
  });

  testWidgets('only the item in front plays, and details open at it', (
    tester,
  ) async {
    final platform = FakeVideoPlatform();
    VideoPlayerPlatform.instance = platform;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const YarnApp());
    // In steps: the list only learns its full length as it is scrolled.
    for (var i = 0; i < 2; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -540));
      await tester.pumpAndSettle();
    }

    Future<void> swipe() async {
      await tester.fling(find.byType(PageView), const Offset(-250, 0), 1000);
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(.zero));
      await tester.pumpAndSettle();
    }

    expect(find.text('1/3'), findsOneWidget);
    final first = platform.current;

    await swipe();
    // A photo is in front.
    expect(platform.playing, isEmpty);

    await swipe();
    final last = platform.current;
    expect(last, isNot(first));

    await tester.tap(find.text('3/3'));
    await tester.pumpAndSettle();
    expect(find.byType(PostDetailsScreen), findsOneWidget);
    expect(find.byTooltip('Full screen'), findsOneWidget);
    expect(platform.current, isNot(last));

    // Dragging the seek bar does not turn the page.
    await tester.drag(find.byType(Slider), const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Photo 2 of 3'), findsOneWidget);
  });
}
