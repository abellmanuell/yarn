import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:yarn/data/repositories/auth_repository_remote.dart';
import 'package:yarn/data/repositories/message_repository_remote.dart';
import 'package:yarn/data/repositories/post_repository_remote.dart';
import 'package:yarn/data/repositories/user_repository_remote.dart';
import 'package:yarn/data/services/api_json.dart';
import 'package:yarn/data/services/session_store.dart';
import 'package:yarn/domain/app_exception.dart';
import 'package:yarn/domain/models/media.dart';
import 'package:yarn/domain/models/picked_media.dart';
import 'package:yarn/domain/models/post_source.dart';
import 'package:yarn/ui/post/view_models/post_list.dart';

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

  test('deleted posts leave every list, even one still loading', () async {
    var deleteStatus = 500;
    Completer<void>? hold;
    final queries = <String>[];
    final posts = repository((request) async {
      if (request.method == 'DELETE') {
        return deleteStatus == 204
            ? http.Response('', 204)
            : errorResponse(
                deleteStatus,
                deleteStatus == 404 ? 'NOT_FOUND' : 'X',
              );
      }
      queries.add(request.url.query);
      await hold?.future;
      return request.url.query.contains('cursor')
          ? jsonResponse({
              'posts': [postJson('p3')],
              'nextCursor': null,
            })
          : jsonResponse({
              'posts': [postJson('p1'), postJson('p2')],
              'nextCursor': 'next',
            });
    });
    final list = PostList(posts, PostSource.discover);
    addTearDown(list.dispose);
    List<String> ids() => [for (final post in list.posts) post.id];
    await list.load();
    final [first, second] = list.posts;

    await expectLater(posts.deletePost(first), throwsA(isA<AppException>()));
    expect(ids(), ['p1', 'p2']);

    deleteStatus = 204;
    hold = Completer();
    final refresh = list.refresh();
    await pumpEventQueue();
    await posts.deletePost(first);
    expect(ids(), ['p2']);
    hold.complete();
    await refresh;
    expect(ids(), ['p2']);

    // Gone already counts as deleted. An emptied list fetches more.
    deleteStatus = 404;
    await posts.deletePost(second);
    await pumpEventQueue();
    expect(ids(), ['p3']);
    expect(queries.last, contains('cursor=next'));
  });

  test('trying again repeats the refresh that failed', () async {
    var offline = false;
    final queries = <String>[];
    final posts = repository((request) async {
      queries.add(request.url.query);
      if (offline) throw http.ClientException('offline');
      return jsonResponse({
        'posts': [postJson('p1')],
        'nextCursor': 'next',
      });
    });
    final list = PostList(posts, PostSource.discover);
    addTearDown(list.dispose);
    await list.load();
    offline = true;
    await list.refresh();
    expect(list.error, isNotNull);
    offline = false;
    await list.retry();
    expect(queries.last, 'feed=discover');
    expect(list.posts, hasLength(1));
  });

  test('searches, and leaves the community out of new posts', () async {
    final requests = <http.Request>[];
    Future<http.Response> server(http.Request request) async {
      requests.add(request);
      if (request.method == 'POST') {
        return jsonResponse({'post': postJson('p1')}, status: 201);
      }
      return jsonResponse({
        'users': [userJson],
        'posts': <Json>[],
        'nextCursor': null,
      });
    }

    final posts = repository(server);
    final users = UserRepositoryRemote(
      api: apiClient(server),
      currentUser: userFromJson(userJson),
      onUserChanged: (_) {},
    );
    addTearDown(users.dispose);

    expect((await users.search('@am & co')).single.handle, '@ama');
    await posts.fetchPosts(const PostsMatching('a b'));
    await posts.fetchPosts(PostsBy(userFromJson(userJson)));
    await posts.createPost(text: 'Hi', mediaIds: []);
    expect(requests[0].url.queryParameters, {'search': '@am & co'});
    expect(requests[1].url.queryParameters, {'search': 'a b'});
    expect(requests[2].url.queryParameters, {'author': 'ama'});
    expect(requests[3].body, '{"text":"Hi","mediaIds":[]}');
  });

  test('messages: reads the inbox, and tells when the count changes', () async {
    var unread = 2;
    final sent = <String>[];
    const messageJson = {
      'id': 'm1',
      'senderId': 'u1',
      'text': 'Hey',
      'createdAt': '2027-01-01T23:00:55.254Z',
    };
    final messages = MessageRepositoryRemote(
      api: apiClient((request) async {
        sent.add('${request.method} ${request.url.path} ${request.body}');
        return switch (request.method) {
          'POST' => jsonResponse({'message': messageJson}, status: 201),
          'PUT' => http.Response('', 204),
          _ when request.url.path.endsWith('/messages') => jsonResponse({
            'conversations': [
              {'user': userJson, 'lastMessage': messageJson, 'unreadCount': 2},
            ],
            'nextCursor': null,
            'unreadCount': unread,
          }),
          _ => jsonResponse({
            'messages': [messageJson],
            'nextCursor': 'next',
          }),
        };
      }),
    );
    addTearDown(messages.dispose);
    var notified = 0;
    messages.addListener(() => notified++);

    final inbox = await messages.fetchConversations();
    expect(inbox.items.single.user.handle, '@ama');
    expect(inbox.items.single.unreadCount, 2);
    expect(messages.unreadCount, 2);
    await messages.refreshUnreadCount();
    expect(notified, 1);
    unread = 0;
    await messages.refreshUnreadCount();
    expect(notified, 2);

    final user = inbox.items.single.user;
    expect((await messages.fetchMessages(user)).nextCursor, 'next');
    sent.clear();
    expect((await messages.send(user, 'Hey')).text, 'Hey');
    await messages.markRead(user);
    expect(sent, [
      'POST /api/v1/messages/u1 {"text":"Hey"}',
      'PUT /api/v1/messages/u1/read ',
    ]);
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
