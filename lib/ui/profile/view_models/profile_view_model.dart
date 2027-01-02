import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:yarn/data/repositories/auth_repository.dart';
import 'package:yarn/data/repositories/post_repository.dart';
import 'package:yarn/data/repositories/story_repository.dart';
import 'package:yarn/data/repositories/user_repository.dart';
import 'package:yarn/domain/app_exception.dart';
import 'package:yarn/domain/models/post_source.dart';
import 'package:yarn/domain/models/profile_stats.dart';
import 'package:yarn/domain/models/story.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/ui/post/view_models/post_list.dart';

enum ProfileTab { posts, mentions }

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required PostRepository postRepository,
    required this._auth,
    required this._stories,
    required this._users,
  }) : _lists = {
         .posts: PostList(postRepository, PostSource.mine),
         .mentions: PostList(postRepository, PostSource.mentions),
       },
       _shownUser = _users.currentUser {
    for (final list in _lists.values) {
      list.addListener(notifyListeners);
    }
    _users.addListener(_usersChanged);
    unawaited(posts.load());
    unawaited(_loadStats());
  }

  final AuthRepository _auth;
  final StoryRepository _stories;
  final UserRepository _users;
  final Map<ProfileTab, PostList> _lists;

  User _shownUser;
  ProfileTab _tab = .posts;
  ProfileStats? _stats;
  bool _disposed = false;

  ProfileTab get tab => _tab;
  User get user => _users.currentUser;

  /// Null until loaded.
  ProfileStats? get stats => _stats;
  List<Story> get stories => _stories.profileStories;
  PostList get posts => _lists[_tab]!;

  void selectTab(ProfileTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
    unawaited(posts.load());
  }

  Future<void> refresh() => (posts.refresh(), _loadStats()).wait;

  Future<void> signOut() => _auth.signOut();

  void _usersChanged() {
    if (identical(user, _shownUser)) return;
    // Their own posts show their new name and photo.
    _shownUser = user;
    notifyListeners();
    for (final list in _lists.values) {
      unawaited(list.reload());
    }
  }

  Future<void> _loadStats() async {
    try {
      final stats = await _users.fetchStats();
      if (_disposed) return;
      _stats = stats;
      notifyListeners();
    } on AppException {
      // The posts below load at the same time, and say what's wrong.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _users.removeListener(_usersChanged);
    for (final list in _lists.values) {
      list.dispose();
    }
    super.dispose();
  }
}
