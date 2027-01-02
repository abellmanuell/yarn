import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:yarn/data/repositories/post_repository.dart';
import 'package:yarn/data/repositories/user_repository.dart';
import 'package:yarn/domain/app_exception.dart';
import 'package:yarn/domain/models/post_source.dart';
import 'package:yarn/domain/models/profile_stats.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/ui/post/view_models/post_list.dart';

/// Somebody else's profile.
class UserProfileViewModel extends ChangeNotifier {
  UserProfileViewModel({
    required this._user,
    required this._users,
    required PostRepository posts,
  }) : posts = PostList(posts, PostsBy(_user)) {
    this.posts.addListener(notifyListeners);
    unawaited(this.posts.load());
    unawaited(_load());
  }

  final UserRepository _users;
  final PostList posts;

  User _user;
  ProfileStats? _stats;
  bool? _following;
  bool _disposed = false;

  User get user => _user;

  /// Null until they load.
  ProfileStats? get stats => _stats;

  /// Whether the current user follows them. Null until it's known.
  bool? get following => _following;

  Future<void> refresh() => (posts.refresh(), _load()).wait;

  Future<void> _load() async {
    try {
      final profile = await _users.fetchProfile(_user);
      if (_disposed) return;
      _user = profile.user;
      _stats = profile.stats;
      _following = profile.followedByMe;
      notifyListeners();
    } on AppException {
      // The posts show what went wrong.
    }
  }

  Future<void> toggleFollowing() async {
    final before = _following;
    if (before == null) return;
    _following = !before;
    notifyListeners();
    try {
      await _users.setFollowing(_user, following: !before);
    } on AppException {
      _following = before;
      if (!_disposed) notifyListeners();
      rethrow;
    }
    // Their follower count changed.
    if (!_disposed) await _load();
  }

  @override
  void dispose() {
    _disposed = true;
    posts.dispose();
    super.dispose();
  }
}
