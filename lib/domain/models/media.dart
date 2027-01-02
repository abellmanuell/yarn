/// Something shown in a post.
sealed class Media {
  const Media();
}

class Photo extends Media {
  const Photo(this.source);

  /// URL or asset path.
  final String source;
}

class Video extends Media {
  const Video({
    required this.source,
    required this.cover,
    required this.duration,
    required this.aspectRatio,
  });

  /// URL or asset path.
  final String source;

  /// URL or asset path of the image shown until the video plays.
  final String cover;

  final Duration duration;

  /// Width divided by height.
  final double aspectRatio;
}
