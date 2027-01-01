class Video {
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
