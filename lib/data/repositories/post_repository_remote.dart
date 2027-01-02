import 'package:yarn/data/repositories/post_repository.dart';
import 'package:yarn/data/services/api_client.dart';
import 'package:yarn/data/services/api_json.dart';
import 'package:yarn/domain/app_exception.dart';
import 'package:yarn/domain/models/comment.dart';
import 'package:yarn/domain/models/page.dart';
import 'package:yarn/domain/models/picked_media.dart';
import 'package:yarn/domain/models/post.dart';
import 'package:yarn/domain/models/post_source.dart';
import 'package:yarn/domain/models/user.dart';

class PostRepositoryRemote extends PostRepository {
  PostRepositoryRemote({required this._api, required this._currentUser});

  final ApiClient _api;

  /// Asked each time, since their handle can change.
  final User Function() _currentUser;
  final _latest = <String, Post>{};
  final _deletedIds = <String>{};

  /// Changes being sent: what the user wants now, and when it's settled.
  final _wanted = <String, Object?>{};
  final _sending = <String, Future<void>>{};

  @override
  Future<Page<Post>> fetchPosts(PostSource source, {String? cursor}) async {
    final json = await _api.send(
      'GET',
      '/posts',
      query: {
        ...switch (source) {
          DiscoverPosts() => {'feed': 'discover'},
          FollowingPosts() => {'feed': 'following'},
          MyPosts() => {'author': bareHandle(_currentUser())},
          MyMentions() => {'mentioning': bareHandle(_currentUser())},
          PostsBy(:final user) => {'author': bareHandle(user)},
          PostsMatching(:final text) => {'search': text},
        },
        'cursor': ?cursor,
      },
    );
    final page = pageFromJson(json, 'posts', postFromJson);
    for (final post in page.items) {
      _latest[post.id] = post;
    }
    notifyListeners();
    return page;
  }

  @override
  Post latest(Post post) => _latest[post.id] ?? post;

  @override
  Set<String> get deletedIds => _deletedIds;

  @override
  Future<void> deletePost(Post post) async {
    try {
      await _api.send('DELETE', '/posts/${post.id}');
    } on AppException catch (error) {
      // Already deleted, perhaps on another device.
      if (error.code != 'NOT_FOUND') rethrow;
    }
    _deletedIds.add(post.id);
    notifyListeners();
  }

  @override
  Future<void> setReaction(Post post, String? emoji) {
    final path = '/posts/${post.id}/reaction';
    return _change<String?>(
      path,
      from: latest(post).myReaction,
      to: emoji,
      show: (emoji) => _update(latest(post).withReaction(emoji)),
      send: (emoji) => emoji == null
          ? _api.send('DELETE', path)
          : _api.send('PUT', path, body: {'emoji': emoji}),
    );
  }

  @override
  Future<void> setSaved(Post post, {required bool saved}) {
    final path = '/posts/${post.id}/save';
    return _change<bool>(
      path,
      from: latest(post).saved,
      to: saved,
      show: (saved) => _update(latest(post).withSaved(saved)),
      send: (saved) => _api.send(saved ? 'PUT' : 'DELETE', path),
    );
  }

  @override
  Future<Page<Comment>> fetchComments(Post post, {String? cursor}) async {
    final json = await _api.send(
      'GET',
      '/posts/${post.id}/comments',
      query: {'limit': '50', 'cursor': ?cursor},
    );
    return pageFromJson(json, 'comments', commentFromJson);
  }

  @override
  Future<Comment> addComment(Post post, String text) async {
    final json = await _api.send(
      'POST',
      '/posts/${post.id}/comments',
      body: {'text': text},
    );
    final current = latest(post);
    _update(current.withCommentCount(current.commentCount + 1));
    return commentFromJson(json['comment'] as Json);
  }

  @override
  Future<String> uploadMedia(PickedMedia media) async {
    final json = await _api.upload(
      '/media',
      // The server works out the exact format from the file itself.
      contentType: media.isVideo ? 'video/mp4' : 'image/jpeg',
      length: await media.length(),
      open: media.openRead,
    );
    return (json['media'] as Json)['id'] as String;
  }

  @override
  Future<Post> createPost({
    required String text,
    required List<String> mediaIds,
  }) async {
    final json = await _api.send(
      'POST',
      '/posts',
      body: {'text': text, 'mediaIds': mediaIds},
    );
    final post = postFromJson(json['post'] as Json);
    _update(post);
    return post;
  }

  void _update(Post post) {
    _latest[post.id] = post;
    notifyListeners();
  }

  /// Shows a change at once, then sends it. Further changes to the same [key]
  /// wait their turn, and only the last of them is sent, so quick taps can't
  /// reach the server out of order.
  Future<void> _change<T>(
    String key, {
    required T from,
    required T to,
    required void Function(T) show,
    required Future<void> Function(T) send,
  }) {
    _wanted[key] = to;
    show(to);

    Future<void> settle() async {
      var confirmed = from;
      try {
        while (_wanted[key] != confirmed) {
          final next = _wanted[key] as T;
          await send(next);
          confirmed = next;
        }
      } finally {
        _wanted.remove(key);
        _sending.remove(key);
        show(confirmed);
      }
    }

    return _sending[key] ??= Future.microtask(settle);
  }
}
