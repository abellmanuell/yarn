import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yarn/domain/models/media.dart';
import 'package:yarn/ui/post/widgets/post_video.dart';

/// A video filling the screen, turned sideways if it is wide.
class VideoScreen extends StatefulWidget {
  const VideoScreen(this.video, {super.key});

  final Video video;

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(SystemChrome.setEnabledSystemUIMode(.immersiveSticky));
  }

  @override
  void dispose() {
    unawaited(SystemChrome.setEnabledSystemUIMode(.edgeToEdge));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Turns the video rather than the device: iOS can otherwise stay sideways
    // after this screen closes.
    final sideways =
        widget.video.aspectRatio > 1 &&
        MediaQuery.orientationOf(context) == .portrait;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: .light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: RotatedBox(
            quarterTurns: sideways ? 1 : 0,
            child: Center(
              child: PostVideo.withControls(
                widget.video,
                // Never cropped.
                minAspectRatio: widget.video.aspectRatio,
                fullScreen: true,
                onToggleFullScreen: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
