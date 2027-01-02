import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:yarn/domain/models/media.dart';

/// What the app's video players share: whose turn it is to play, whether sound
/// is on, and how far each video has got.
class VideoSession extends ChangeNotifier {
  final _positions = <String, Duration>{};
  Object? _active;
  bool _muted = true;
  bool _disposed = false;

  bool get muted => _muted;

  void toggleMuted() {
    _muted = !_muted;
    notifyListeners();
  }

  bool isActive(Object player) => identical(_active, player);

  /// Gives [player] the turn if nobody has it. Returns whether it has the turn.
  bool claim(Object player) {
    _active ??= player;
    return isActive(player);
  }

  /// Ends [player]'s turn and lets waiting players know.
  void release(Object player) {
    if (!isActive(player)) return;
    _active = null;
    // Players release while the widget tree is being torn down, when the
    // others cannot rebuild yet.
    scheduleMicrotask(() {
      if (!_disposed) notifyListeners();
    });
  }

  /// Where [video] was last stopped, in any player.
  Duration? positionOf(Video video) => _positions[video.source];

  void savePosition(Video video, Duration position) =>
      _positions[video.source] = position;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
