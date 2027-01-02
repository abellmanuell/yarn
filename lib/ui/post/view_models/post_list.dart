import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:yarn/data/repositories/post_repository.dart';
import 'package:yarn/domain/app_exception.dart';
import 'package:yarn/domain/models/post.dart';
import 'package:yarn/domain/models/post_source.dart';

/// A list of posts that loads a page at a time.
class PostList extends ChangeNotifier {
  PostList(this._repository, this._source) {
    _repository.addListener(_dropDeleted);
  }

  final PostRepository _repository;
  final PostSource _source;

  List<Post> _posts = const [];
  String? _nextCursor;

  /// What the last request asked for.
  String? _requestedCursor;
  bool _loaded = false;
  bool _loading = false;
  String? _error;
  bool _disposed = false;

  /// Counts requests, so an overtaken one can be ignored.
  int _request = 0;

  List<Post> get posts => _posts;
  bool get loading => _loading;

  /// Why the last load failed, if it did.
  String? get error => _error;

  /// Whether the whole list turned out to be empty.
  bool get isEmpty => _loaded && _posts.isEmpty && _nextCursor == null;

  /// Loads the first page, unless that has been done.
  Future<void> load() async {
    if (!_loaded && !_loading) await refresh();
  }

  /// Starts again from the newest posts, keeping the old ones until they load.
  Future<void> refresh() => _fetch(null);

  /// Starts again if the list is in use, to show a change made elsewhere.
  Future<void> reload() async {
    if (_loaded) await refresh();
  }

  /// Loads the next page, if there is one and nothing else is happening.
  Future<void> loadMore() async {
    if (_nextCursor case final cursor? when !_loading && _error == null) {
      await _fetch(cursor);
    }
  }

  /// Repeats whatever failed.
  Future<void> retry() => _fetch(_requestedCursor);

  Future<void> _fetch(String? cursor) async {
    final request = ++_request;
    _requestedCursor = cursor;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final page = await _repository.fetchPosts(_source, cursor: cursor);
      if (_disposed || request != _request) return;
      _posts = _withoutDeleted([if (cursor != null) ..._posts, ...page.items]);
      _nextCursor = page.nextCursor;
      _loaded = true;
    } on AppException catch (error) {
      if (_disposed || request != _request) return;
      _error = error.message;
    }
    _loading = false;
    notifyListeners();
  }

  List<Post> _withoutDeleted(List<Post> posts) => [
    for (final post in posts)
      if (!_repository.deletedIds.contains(post.id)) post,
  ];

  void _dropDeleted() {
    final left = _withoutDeleted(_posts);
    if (left.length == _posts.length) return;
    _posts = left;
    notifyListeners();
    // With nothing to scroll, the next page wouldn't load by itself.
    if (left.isEmpty) unawaited(loadMore());
  }

  @override
  void dispose() {
    _disposed = true;
    _repository.removeListener(_dropDeleted);
    super.dispose();
  }
}
