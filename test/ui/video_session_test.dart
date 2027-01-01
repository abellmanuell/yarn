import 'package:flutter_test/flutter_test.dart';
import 'package:yarn/ui/post/view_models/video_session.dart';

void main() {
  test('one player at a time, and the next is told when it is free', () async {
    final session = VideoSession();
    addTearDown(session.dispose);
    final first = Object();
    final second = Object();
    expect(session.claim(first), isTrue);
    expect(session.claim(second), isFalse);

    var notified = 0;
    session.addListener(() => notified++);
    session.release(second);
    session.release(first);
    await pumpEventQueue();
    expect(notified, 1);
    expect(session.claim(second), isTrue);
  });
}
