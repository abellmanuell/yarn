import 'package:material_ui/material_ui.dart';

/// Up to three overlapping photos: the outer two tilted outwards, the middle
/// one upright and in front. The bottom edge is cropped.
class PhotoFan extends StatelessWidget {
  const PhotoFan(this.photos, {super.key});

  final List<String> photos;

  static const _tilt = 0.12;

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) return const SizedBox.shrink();

    return Semantics(
      image: true,
      label: photos.length == 1 ? '1 photo' : '${photos.length} photos',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return SizedBox(
            height: width * 0.56,
            child: ClipRect(
              child: Stack(
                clipBehavior: .none,
                children: [
                  if (photos.length > 1)
                    _photo(
                      photos[0],
                      width,
                      left: 0.07,
                      top: 0.06,
                      turn: -_tilt,
                    ),
                  if (photos.length > 2)
                    _photo(
                      photos[2],
                      width,
                      left: 0.50,
                      top: 0.03,
                      turn: _tilt,
                    ),
                  _photo(
                    photos.length == 1 ? photos[0] : photos[1],
                    width,
                    left: 0.285,
                    top: 0.095,
                  ),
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
    String asset,
    double width, {
    required double left,
    required double top,
    double turn = 0,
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
          child: Image.asset(asset, fit: .cover, excludeFromSemantics: true),
        ),
      ),
    );
  }
}
