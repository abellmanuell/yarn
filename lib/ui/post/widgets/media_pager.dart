import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/widgets/app_image.dart';
import 'package:yarn/domain/models/media.dart';
import 'package:yarn/routing/app_routes.dart';
import 'package:yarn/ui/post/widgets/page_dots.dart';
import 'package:yarn/ui/post/widgets/post_video.dart';

/// A post's photos and videos in full, one per page. Videos have controls.
class MediaPager extends StatefulWidget {
  const MediaPager(this.media, {super.key, this.initialIndex = 0});

  final List<Media> media;
  final int initialIndex;

  @override
  State<MediaPager> createState() => _MediaPagerState();
}

class _MediaPagerState extends State<MediaPager> {
  /// Photos are cropped to this shape, and taller videos too.
  static const _tallest = 3 / 4;

  late final _pages = PageController(initialPage: widget.initialIndex);
  late int _page = widget.initialIndex;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = widget.media;
    // Every page is as tall as the tallest item needs.
    final shape = media
        .map(
          (item) => switch (item) {
            Photo() => _tallest,
            Video(:final aspectRatio) => math.max(aspectRatio, _tallest),
          },
        )
        .reduce(math.min);

    return Column(
      children: [
        AspectRatio(
          aspectRatio: shape,
          child: ClipRRect(
            borderRadius: .circular(18),
            child: PageView.builder(
              controller: _pages,
              itemCount: media.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (_, index) => switch (media[index]) {
                Photo(:final source) => AppImage(
                  source,
                  semanticLabel: 'Photo ${index + 1} of ${media.length}',
                ),
                final Video video => ColoredBox(
                  color: Colors.black,
                  child: Center(
                    child: PostVideo.withControls(
                      video,
                      minAspectRatio: _tallest,
                      onToggleFullScreen: () =>
                          Navigator.of(context).push(AppRoutes.video(video)),
                    ),
                  ),
                ),
              },
            ),
          ),
        ),
        if (media.length > 1) ...[
          const SizedBox(height: 14),
          PageDots(count: media.length, current: _page),
        ],
      ],
    );
  }
}
