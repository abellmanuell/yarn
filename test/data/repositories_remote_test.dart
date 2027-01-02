import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:yarn/data/repositories/auth_repository_remote.dart';
import 'package:yarn/data/repositories/post_repository_remote.dart';
import 'package:yarn/data/repositories/user_repository_remote.dart';
import 'package:yarn/data/services/api_json.dart';
import 'package:yarn/data/services/session_store.dart';
import 'package:yarn/domain/app_exception.dart';
import 'package:yarn/domain/models/media.dart';
import 'package:yarn/domain/models/picked_media.dart';

import '../support/fake_server.dart';

void main() {
  PostRepositoryRemote repository(Handler handler) {
    final posts = PostRepositoryRemote(
      api: apiClient(handler),
      currentUser: () => userFromJson(userJson),
    );
    addTearDown(posts.dispose);
    return posts;
  }

  test('reads posts, and asks for the right ones', () async {
    final queries = <String>[];
    final posts = repository((request) async {
      queries.add(request.url.query);
      return jsonResponse({
        'posts': [postJson('p1')],
        'nextCursor': 'next',
      });
    });
    final page = await posts.fetchPosts(.discover);
    await posts.fetchPosts(.mine, cursor: 'next');
    await posts.fetchPosts(.mentions);
    expect(queries, [
      'feed=discover',
      'author=ama&cursor=next',
      'mentioning=ama',
    ]);

    expect(page.nextCursor, 'next');
    final post = page.items.single;
    expect(post.author.handle, '@ama');
    expect(post.author.avatar, isNull);
    final video = post.media.single as Video;
    expect(video.aspectRatio, closeTo(16 / 9, 0.001));
    expect(video.duration, const Duration(milliseconds: 12553));
  });

  test('quick taps show at once, and only the last one left is sent', () async {
    final sent = <String>[];
    final replies = <Completer<http.Response>>[];
    final posts = repository((request) {
      sent.add('${request.method} ${request.body}');
      replies.add(Completer());
      return replies.last.future;
    });
    final post = postFromJson(postJson('p1'));

    final changes = [
      posts.setReaction(post, '🔥'),
      posts.setReaction(post, null),
      posts.setReaction(post, '👏'),
    ];
    expect(posts.latest(post).myReaction, '👏');
    expect(posts.latest(post).reactionCount, 6);
    await pumpEventQueue();
    expect(sent, ['PUT {"emoji":"👏"}']);

    // Changed again while that is on its way.
    changes.add(posts.setReaction(post, null));
    replies[0].complete(http.Response('', 204));
    await pumpEventQueue();
    expect(sent, hasLength(2));
    expect(sent.last, 'DELETE ');
    replies[1].complete(http.Response('', 204));
    await Future.wait(changes);
    expect(posts.latest(post).myReaction, isNull);
    expect(posts.latest(post).reactionCount, 5);

    // Changing nothing finishes, and does not block later changes.
    await posts.setReaction(post, null);
    final again = posts.setReaction(post, '🔥');
    await pumpEventQueue();
    replies[2].complete(http.Response('', 204));
    await again;
    expect(posts.latest(post).myReaction, '🔥');
  });

  test('a failed change is undone', () async {
    final posts = repository((_) async => errorResponse(500, 'X'));
    final post = postFromJson(postJson('p1', myReaction: '🔥'));
    final change = posts.setReaction(post, null);
    expect(posts.latest(post).reactionCount, 4);
    await expectLater(change, throwsA(isA<AppException>()));
    expect(posts.latest(post).myReaction, '🔥');
    expect(posts.latest(post).reactionCount, 5);
  });

  group('session', () {
    Future<http.Response> server(http.Request request) async =>
        switch (request.url.path) {
          '/api/v1/auth/login' => jsonResponse({
            'user': userJson,
            'accessToken': 'a',
            'refreshToken': 'r',
          }),
          '/api/v1/auth/logout' => http.Response('', 204),
          _ => errorResponse(401, 'UNAUTHORIZED'),
        };

    test('is remembered until signing out', () async {
      final store = _MemoryStore();
      final auth = AuthRepositoryRemote(api: apiClient(server), store: store);
      await auth.signIn(email: 'a@example.com', password: 'x');
      expect(auth.currentUser!.name, 'Ama Mensah');

      final api = apiClient(server)..tokens = null;
      final next = AuthRepositoryRemote(api: api, store: store);
      await next.restore();
      expect(next.currentUser!.handle, '@ama');
      expect(api.tokens, (access: 'a', refresh: 'r'));

      await next.signOut();
      expect(next.currentUser, isNull);
      expect(store.saved, isNull);
    });

    test('ending on the server signs out here', () async {
      final store = _MemoryStore();
      final api = apiClient(server);
      final auth = AuthRepositoryRemote(api: api, store: store);
      await auth.signIn(email: 'a@example.com', password: 'x');
      var notified = 0;
      auth.addListener(() => notified++);

      await expectLater(
        api.send('GET', '/users/me'),
        throwsA(isA<AppException>()),
      );
      await pumpEventQueue();
      expect(auth.currentUser, isNull);
      expect(store.saved, isNull);
      expect(notified, 1);
    });

    test('keeps profile changes', () async {
      final store = _MemoryStore();
      final requests = <String>[];
      final api = apiClient((request) async {
        if (request.url.path.endsWith('/login')) return server(request);
        requests.add('${request.method} ${request.url.path} ${request.body}');
        return jsonResponse({
          'user': {...userJson, 'avatarUrl': 'http://api.test/media/a.webp'},
        });
      });
      final auth = AuthRepositoryRemote(api: api, store: store);
      await auth.signIn(email: 'a@example.com', password: 'x');
      final users = UserRepositoryRemote(
        api: api,
        currentUser: auth.currentUser!,
        onUserChanged: auth.rememberUser,
      );
      addTearDown(users.dispose);
      var notified = 0;
      users.addListener(() => notified++);

      await users.setPhoto(_TextPhoto());
      expect(requests.single, 'PUT /api/v1/users/me/avatar photo');
      expect(users.currentUser.avatar, 'http://api.test/media/a.webp');
      expect(auth.currentUser!.avatar, users.currentUser.avatar);
      expect(store.saved, contains('a.webp'));

      // The same answer again is not a change.
      await users.updateProfile(name: 'Ama Mensah', handle: '@ama');
      expect(notified, 1);
    });

    test('that cannot be read is ignored', () async {
      final store = _MemoryStore()..saved = jsonEncode({'user': 1});
      final api = apiClient(server)..tokens = null;
      final auth = AuthRepositoryRemote(api: api, store: store);
      await auth.restore();
      expect(auth.currentUser, isNull);
      expect(api.tokens, isNull);
    });
  });
}

class _MemoryStore implements SessionStore {
  String? saved;

  @override
  Future<String?> read() async => saved;

  @override
  Future<void> write(String? session) async => saved = session;
}

class _TextPhoto implements PickedMedia {
  @override
  bool get isVideo => false;

  @override
  Future<Uint8List> readAsBytes() async => utf8.encode('photo');

  @override
  Future<int> length() async => 5;

  @override
  Stream<List<int>> openRead() => Stream.fromFuture(readAsBytes());
}
