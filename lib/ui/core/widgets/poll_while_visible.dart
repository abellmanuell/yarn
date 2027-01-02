import 'dart:async';

import 'package:flutter/widgets.dart';

/// Calls [onPoll] when its screen comes into view, then every [interval] until
/// another screen covers it or the app goes to the background.
class PollWhileVisible extends StatefulWidget {
  const PollWhileVisible({
    super.key,
    required this.interval,
    required this.onPoll,
    required this.child,
  });

  final Duration interval;
  final Future<void> Function() onPoll;
  final Widget child;

  @override
  State<PollWhileVisible> createState() => _PollWhileVisibleState();
}

class _PollWhileVisibleState extends State<PollWhileVisible>
    with WidgetsBindingObserver {
  Timer? _timer;
  bool _inFront = false;
  bool _polling = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _inFront = ModalRoute.isCurrentOf(context) ?? true;
    _update();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _update();

  void _update() {
    final awake = switch (WidgetsBinding.instance.lifecycleState) {
      null || .resumed || .inactive => true,
      .hidden || .paused || .detached => false,
    };
    final active = _inFront && awake;
    if (active == (_timer != null)) return;
    if (active) {
      _timer = Timer.periodic(widget.interval, (_) => unawaited(_poll()));
      // Not during a build, which this may be part of.
      scheduleMicrotask(() => unawaited(_poll()));
    } else {
      _timer!.cancel();
      _timer = null;
    }
  }

  Future<void> _poll() async {
    if (!mounted || _polling) return;
    _polling = true;
    try {
      await widget.onPoll();
    } finally {
      _polling = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
