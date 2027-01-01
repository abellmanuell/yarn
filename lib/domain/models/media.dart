/// Something shown in a post.
sealed class Media {
  const Media();
}

class Photo extends Media {
  const Photo(this.asset);

  /// Asset path.
  final String asset;
}

class Video extends Media {
  const Video({
    required this.asset,
    required this.cover,
    required this.duration,
    required this.aspectRatio,
  });

  /// Asset path.
  final String asset;

  /// Asset path of the image shown until the video plays.
  final String cover;

  final Duration duration;

  /// Width divided by height.
  final double aspectRatio;
}
