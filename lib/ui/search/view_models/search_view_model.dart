import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:yarn/data/repositories/post_repository.dart';
import 'package:yarn/data/repositories/user_repository.dart';
import 'package:yarn/domain/app_exception.dart';
import 'package:yarn/domain/models/post_source.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/ui/post/view_models/post_list.dart';

enum SearchTab { people, posts }

/// Finds people and posts as the user types.
class SearchViewModel extends ChangeNotifier {
  SearchViewModel({required this._users, required this._postRepository});

  static const maxLength = 80;

  /// How long to wait for more typing.
  static const _pause = Duration(milliseconds: 300);

  final UserRepository _users;
  final PostRepository _postRepository;

  String _query = '';
  SearchTab _tab = .people;
  Timer? _timer;
  List<User>? _people;
  PostList? _posts;
  String? _error;

  /// Counts searches, so an overtaken one can be ignored.
  int _request = 0;
  bool _disposed = false;

  String get query => _query;
  SearchTab get tab => _tab;

  /// Null until the first results arrive. Kept while newer ones load.
  List<User>? get people => _people;

  /// Null until there is something to look for.
  PostList? get posts => _posts;

  /// Why people couldn't be searched, if they couldn't.
  String? get error => _error;

  set query(String value) {
    final query = value.trim();
    if (query == _query) return;
    _query = query;
    _timer?.cancel();
    if (query.isEmpty) {
      _request++;
      _people = null;
      _error = null;
      _setPosts(null);
    } else {
      _timer = Timer(_pause, () => unawaited(search()));
    }
    notifyListeners();
  }

  void selectTab(SearchTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
    _loadPosts();
  }

  /// Searches now, rather than after a pause.
  Future<void> search() async {
    _timer?.cancel();
    // An `@` alone matches everyone.
    if (_query.replaceFirst('@', '').isEmpty) return;
    final request = ++_request;
    _error = null;
    _setPosts(PostList(_postRepository, PostsMatching(_query)));
    notifyListeners();
    _loadPosts();
    try {
      final people = await _users.search(_query);
      if (_disposed || request != _request) return;
      _people = people;
    } on AppException catch (error) {
      if (_disposed || request != _request) return;
      _people = null;
      _error = error.message;
    }
    notifyListeners();
  }

  /// Only once they're looked at.
  void _loadPosts() {
    if (_tab == .posts) unawaited(_posts?.load());
  }

  void _setPosts(PostList? posts) {
    _posts?.dispose();
    _posts = posts?..addListener(notifyListeners);
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _posts?.dispose();
    super.dispose();
  }
}
