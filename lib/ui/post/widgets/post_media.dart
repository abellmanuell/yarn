import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/widgets/app_image.dart';
import 'package:yarn/domain/models/media.dart';
import 'package:yarn/ui/core/widgets/overlay_label.dart';
import 'package:yarn/ui/post/widgets/page_dots.dart';
import 'package:yarn/ui/post/widgets/photo_fan.dart';
import 'package:yarn/ui/post/widgets/post_video.dart';

/// Space between the card's edge and its media.
const double _inset = 18;

/// A post's photos and videos in a feed, laid out to suit how many there are.
class PostMedia extends StatelessWidget {
  const PostMedia(this.media, {super.key, required this.onIndexChanged});

  final List<Media> media;

  /// Called when the user swipes to another item.
  final ValueChanged<int> onIndexChanged;

  @override
  Widget build(BuildContext context) {
    final photos = media.whereType<Photo>().toList();
    return switch (media) {
      [] => const SizedBox.shrink(),
      [Photo(:final source)] => _single(
        AspectRatio(
          aspectRatio: 1,
          child: AppImage(source, semanticLabel: '1 photo'),
        ),
      ),
      [final Video video] => _single(PostVideo(video, minAspectRatio: 4 / 5)),
      _ when photos.length == media.length => PhotoFan(photos),
      _ => _MediaStrip(media, onIndexChanged: onIndexChanged),
    };
  }

  static Widget _single(Widget child) => Padding(
    padding: const .symmetric(horizontal: _inset, vertical: 4),
    child: ClipRRect(borderRadius: .circular(18), child: child),
  );
}

/// A swipeable row of photos and videos in one shape, with the next one peeking
/// in.
class _MediaStrip extends StatefulWidget {
  const _MediaStrip(this.media, {required this.onIndexChanged});

  final List<Media> media;
  final ValueChanged<int> onIndexChanged;

  @override
  State<_MediaStrip> createState() => _MediaStripState();
}

class _MediaStripState extends State<_MediaStrip> {
  static const _gap = 10.0;

  /// How much of the row one item and its gap take up.
  static const _itemShare = 0.88;

  final _pages = PageController(viewportFraction: _itemShare);
  int _page = 0;

  /// Square, or wider if every video is, so less of them is cropped.
  late final double _shape = widget.media
      .whereType<Video>()
      .map((video) => video.aspectRatio)
      .reduce(math.min)
      .clamp(1, 4 / 3);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.media.length;
    return Column(
      children: [
        Padding(
          padding: const .only(left: _inset, top: 4),
          child: LayoutBuilder(
            builder: (_, constraints) => SizedBox(
              height: (constraints.maxWidth * _itemShare - _gap) / _shape,
              child: PageView.builder(
                controller: _pages,
                padEnds: false,
                // Lets the previous item reach the card's edge.
                clipBehavior: .none,
                itemCount: count,
                onPageChanged: (page) {
                  setState(() => _page = page);
                  widget.onIndexChanged(page);
                },
                itemBuilder: (_, index) => Padding(
                  padding: const .only(right: _gap),
                  child: ClipRRect(
                    borderRadius: .circular(18),
                    child: _item(index),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        PageDots(count: count, current: _page),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _item(int index) {
    final count = widget.media.length;
    return Stack(
      fit: .expand,
      children: [
        switch (widget.media[index]) {
          Photo(:final source) => AppImage(
            source,
            semanticLabel: 'Photo, ${index + 1} of $count',
          ),
          final Video video => PostVideo(video, minAspectRatio: 1),
        },
        Positioned(
          top: 10,
          right: 10,
          child: ExcludeSemantics(child: OverlayLabel('${index + 1}/$count')),
        ),
      ],
    );
  }
}
