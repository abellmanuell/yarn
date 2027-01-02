import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/widgets/app_image.dart';
import 'package:yarn/domain/models/media.dart';
import 'package:yarn/ui/core/widgets/overlay_label.dart';

/// Two or more overlapping photos, cropped at the bottom edge. A pair tilts
/// apart; otherwise the first three show, with the middle one upright and in
/// front, and a count of the rest.
class PhotoFan extends StatelessWidget {
  const PhotoFan(this.photos, {super.key}) : assert(photos.length > 1);

  final List<Photo> photos;

  static const _tilt = 0.12;

  @override
  Widget build(BuildContext context) {
    final pair = photos.length == 2;
    final hidden = photos.length - 3;

    return Semantics(
      image: true,
      label: '${photos.length} photos',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return SizedBox(
            height: width * 0.56,
            child: ClipRect(
              child: Stack(
                clipBehavior: .none,
                children: pair
                    ? [
                        _photo(0, width, left: 0.1, top: 0.05, turn: -_tilt),
                        _photo(1, width, left: 0.47, top: 0.05, turn: _tilt),
                      ]
                    : [
                        _photo(0, width, left: 0.07, top: 0.06, turn: -_tilt),
                        _photo(
                          2,
                          width,
                          left: 0.50,
                          top: 0.03,
                          turn: _tilt,
                          badge: hidden > 0 ? '+$hidden' : null,
                        ),
                        _photo(1, width, left: 0.285, top: 0.095),
                      ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// [left] and [top] are fractions of the fan's [width].
  Widget _photo(
    int index,
    double width, {
    required double left,
    required double top,
    double turn = 0,
    String? badge,
  }) {
    return Positioned(
      left: width * left,
      top: width * top,
      width: width * 0.43,
      height: width * 0.57,
      child: Transform.rotate(
        angle: turn,
        child: ClipRRect(
          borderRadius: .circular(18),
          child: Stack(
            fit: .expand,
            children: [
              AppImage(photos[index].source),
              if (badge != null)
                Positioned(top: 10, right: 10, child: OverlayLabel(badge)),
            ],
          ),
        ),
      ),
    );
  }
}
