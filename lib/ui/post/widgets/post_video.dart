import 'dart:async';
import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:yarn/ui/core/widgets/app_image.dart';
import 'package:yarn/domain/models/media.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/widgets/overlay_label.dart';
import 'package:yarn/ui/post/view_models/video_session.dart';

/// A video that plays by itself, muted at first, while most of it is on
/// screen. Only one plays at a time, and each carries on from where the same
/// video was last stopped.
class PostVideo extends StatefulWidget {
  /// For feeds: taps, other than on the sound button, fall through to the
  /// parent.
  const PostVideo(this.video, {super.key, required this.minAspectRatio})
    : onToggleFullScreen = null,
      fullScreen = false;

  /// Adds tap to pause, a seek bar and a full-screen button.
  const PostVideo.withControls(
    this.video, {
    super.key,
    required this.minAspectRatio,
    required VoidCallback this.onToggleFullScreen,
    this.fullScreen = false,
  });

  final Video video;

  /// Taller videos are cropped to this shape.
  final double minAspectRatio;

  /// Null when there are no controls.
  final VoidCallback? onToggleFullScreen;
  final bool fullScreen;

  @override
  State<PostVideo> createState() => _PostVideoState();
}

class _PostVideoState extends State<PostVideo> {
  /// How much must be on screen for the video to play.
  static const _minVisible = 0.6;

  late final VideoSession _session;
  VideoPlayerController? _controller;

  /// Every scrollable around the video: the feed, and a row of media.
  List<ScrollableState> _scrollables = const [];
  List<ScrollPosition> _scrolls = const [];
  bool _onTop = false;
  bool _visible = false;
  bool _starting = false;
  bool _failed = false;
  bool _checkScheduled = false;

  /// Whether the user stopped the video. Null until they choose, which means
  /// stopped only if the device asks for reduced motion.
  bool? _paused;
  bool _reduceMotion = false;

  bool get _hasControls => widget.onToggleFullScreen != null;

  bool get _shouldPlay =>
      mounted && _onTop && _visible && !_failed && !(_paused ?? _reduceMotion);

  @override
  void initState() {
    super.initState();
    _session = context.read<VideoSession>()..addListener(_sync);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _onTop = ModalRoute.isCurrentOf(context) ?? true;
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    // A new screen size can move the video without scrolling.
    MediaQuery.sizeOf(context);

    _stopListening();
    _scrollables = [
      for (
        var scrollable = Scrollable.maybeOf(context);
        scrollable != null;
        scrollable = Scrollable.maybeOf(scrollable.context)
      )
        scrollable,
    ];
    _scrolls = [
      for (final scrollable in _scrollables)
        scrollable.position..addListener(_scheduleCheck),
    ];
    _scheduleCheck();
  }

  @override
  void dispose() {
    _stopListening();
    _session.removeListener(_sync);
    _endTurn();
    unawaited(_controller?.dispose());
    super.dispose();
  }

  void _stopListening() {
    for (final scroll in _scrolls) {
      scroll.removeListener(_scheduleCheck);
    }
  }

  /// Checks after the next layout: scrolling is announced before things move.
  void _scheduleCheck() {
    if (_checkScheduled) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      _checkVisible();
    });
  }

  void _checkVisible() {
    if (!mounted) return;
    _visible = _visibleFraction() >= _minVisible;
    _sync();
  }

  double _visibleFraction() {
    final whole = _globalRect(context);
    if (whole == null || whole.isEmpty) return 0;
    var shown = whole;
    for (final scrollable in _scrollables) {
      final viewport = scrollable.mounted
          ? _globalRect(scrollable.context)
          : null;
      if (viewport == null || !shown.overlaps(viewport)) return 0;
      shown = shown.intersect(viewport);
    }
    return (shown.width * shown.height) / (whole.width * whole.height);
  }

  static Rect? _globalRect(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
  }

  /// Plays or pauses to match [_shouldPlay] and whose turn it is.
  void _sync() {
    final controller = _controller;
    if (!_shouldPlay) {
      _endTurn();
      if (controller != null && controller.value.isPlaying) {
        unawaited(controller.pause());
      }
      return;
    }
    if (!_session.claim(this)) return;
    if (controller == null) {
      unawaited(_load());
      return;
    }
    if (!controller.value.isInitialized) return;
    final volume = _session.muted ? 0.0 : 1.0;
    if (controller.value.volume != volume) {
      unawaited(controller.setVolume(volume));
    }
    if (!controller.value.isPlaying && !_starting) {
      unawaited(_start(controller));
    }
  }

  void _endTurn() {
    if (!_session.isActive(this)) return;
    final controller = _controller;
    if (controller != null && controller.value.isInitialized && !_starting) {
      _session.savePosition(widget.video, controller.value.position);
    }
    _session.release(this);
  }

  static VideoPlayerController _controllerFor(String source) {
    // Scrolling past a muted video should not stop the user's music.
    final options = VideoPlayerOptions(mixWithOthers: true);
    return isRemote(source)
        ? VideoPlayerController.networkUrl(
            Uri.parse(source),
            videoPlayerOptions: options,
          )
        : VideoPlayerController.asset(source, videoPlayerOptions: options);
  }

  Future<void> _load() async {
    final controller = _controller = _controllerFor(widget.video.source);
    try {
      await controller.initialize();
      await controller.setLooping(true);
    } on Object catch (error) {
      // Includes platforms without a player, such as Windows and Linux.
      debugPrint('Could not load ${widget.video.source}: $error');
      _failed = true;
    }
    if (!mounted) return;
    setState(() {});
    _sync();
  }

  Future<void> _start(VideoPlayerController controller) async {
    _starting = true;
    try {
      final position = _session.positionOf(widget.video);
      if (position != null && position != controller.value.position) {
        await controller.seekTo(position);
      }
    } finally {
      _starting = false;
    }
    // Things may have moved on while seeking.
    if (_shouldPlay && _session.claim(this)) await controller.play();
  }

  void _togglePaused() {
    setState(() => _paused = !(_paused ?? _reduceMotion));
    _sync();
  }

  void _seek(Duration position) {
    _session.savePosition(widget.video, position);
    unawaited(_controller?.seekTo(position));
  }

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final controller = _controller;

    return AspectRatio(
      aspectRatio: math.max(video.aspectRatio, widget.minAspectRatio),
      child: controller == null
          ? _layers(null, const VideoPlayerValue(duration: .zero))
          : ValueListenableBuilder(
              valueListenable: controller,
              builder: (_, value, _) => _layers(controller, value),
            ),
    );
  }

  Widget _layers(VideoPlayerController? controller, VideoPlayerValue value) {
    final failed = _failed || value.hasError;
    final ready = value.isInitialized && !failed;

    return Stack(
      fit: .expand,
      children: [
        AppImage(
          widget.video.cover,
          semanticLabel: 'Video, ${_clock(widget.video.duration)}',
        ),
        if (ready)
          FittedBox(
            fit: .cover,
            clipBehavior: .hardEdge,
            child: SizedBox.fromSize(
              size: value.size,
              child: VideoPlayer(controller!),
            ),
          ),
        if (_hasControls && !failed)
          Semantics(
            // Not merged with the cover's label.
            container: true,
            button: true,
            label: value.isPlaying ? 'Pause video' : 'Play video',
            child: GestureDetector(behavior: .opaque, onTap: _togglePaused),
          ),
        if (!value.isPlaying && !failed)
          const IgnorePointer(child: Center(child: _PlayBadge())),
        if (failed) const Center(child: OverlayLabel("Can't play this video")),
        Align(
          alignment: .bottomCenter,
          child: _hasControls && ready
              ? _controls(value)
              : _feedOverlay(value, ready: ready),
        ),
      ],
    );
  }

  Widget _feedOverlay(VideoPlayerValue value, {required bool ready}) {
    final left = widget.video.duration - value.position;
    return Padding(
      padding: const .only(left: 10),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            OverlayLabel(_clock(left.isNegative ? .zero : left)),
            const Spacer(),
            if (ready) _soundButton(),
          ],
        ),
      ),
    );
  }

  Widget _controls(VideoPlayerValue value) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: .topCenter,
          end: .bottomCenter,
          colors: [Colors.transparent, Colors.black54],
        ),
      ),
      child: SizedBox(
        // The slider would otherwise cover the whole video.
        height: 44,
        child: Row(
          children: [
            Expanded(
              child: _SeekBar(
                position: value.position,
                duration: value.duration,
                onSeek: _seek,
              ),
            ),
            Text(
              _clock(value.position),
              style: const TextStyle(fontSize: 13, color: Colors.white),
            ),
            _soundButton(),
            IconButton(
              tooltip: widget.fullScreen ? 'Exit full screen' : 'Full screen',
              color: Colors.white,
              onPressed: widget.onToggleFullScreen,
              icon: Icon(
                widget.fullScreen
                    ? CupertinoIcons.fullscreen_exit
                    : CupertinoIcons.fullscreen,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _soundButton() {
    return ListenableBuilder(
      listenable: _session,
      builder: (_, _) => IconButton(
        tooltip: _session.muted ? 'Turn sound on' : 'Turn sound off',
        onPressed: _session.toggleMuted,
        icon: DecoratedBox(
          decoration: const BoxDecoration(
            color: Colors.black45,
            shape: .circle,
          ),
          child: Padding(
            padding: const .all(6),
            child: Icon(
              _session.muted
                  ? CupertinoIcons.speaker_slash_fill
                  : CupertinoIcons.speaker_2_fill,
              size: 16,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  /// 84 seconds → "1:24".
  static String _clock(Duration time) =>
      '${time.inMinutes}:${'${time.inSeconds % 60}'.padLeft(2, '0')}';
}

/// Follows the video, except while being dragged.
class _SeekBar extends StatefulWidget {
  const _SeekBar({
    required this.position,
    required this.duration,
    required this.onSeek,
  });

  final Duration position;
  final Duration duration;
  final ValueChanged<Duration> onSeek;

  @override
  State<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<_SeekBar> {
  double? _dragged;

  @override
  Widget build(BuildContext context) {
    final max = math.max(1.0, widget.duration.inMilliseconds.toDouble());
    final position = widget.position.inMilliseconds.toDouble();
    return SliderTheme(
      data: const SliderThemeData(
        trackHeight: 3,
        activeTrackColor: YarnColors.accent,
        thumbColor: YarnColors.accent,
        inactiveTrackColor: Colors.white38,
        thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
        overlayShape: RoundSliderOverlayShape(overlayRadius: 14),
      ),
      child: Slider(
        max: max,
        value: (_dragged ?? position).clamp(0, max),
        semanticFormatterCallback: (value) =>
            '${(value / 1000).round()} seconds',
        onChanged: (value) => setState(() => _dragged = value),
        onChangeEnd: (value) {
          setState(() => _dragged = null);
          widget.onSeek(Duration(milliseconds: value.round()));
        },
      ),
    );
  }
}

class _PlayBadge extends StatelessWidget {
  const _PlayBadge();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(color: Colors.black45, shape: .circle),
      child: Padding(
        padding: .all(12),
        child: Icon(Icons.play_arrow_rounded, size: 32, color: Colors.white),
      ),
    );
  }
}
