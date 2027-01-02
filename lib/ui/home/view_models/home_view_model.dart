import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:yarn/data/repositories/message_repository.dart';
import 'package:yarn/data/repositories/post_repository.dart';
import 'package:yarn/data/repositories/story_repository.dart';
import 'package:yarn/data/repositories/user_repository.dart';
import 'package:yarn/domain/app_exception.dart';
import 'package:yarn/domain/models/feed.dart';
import 'package:yarn/domain/models/post_source.dart';
import 'package:yarn/domain/models/story.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/ui/post/view_models/post_list.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required PostRepository postRepository,
    required this._stories,
    required this._users,
    required this._messages,
  }) : _lists = {
         .discover: PostList(postRepository, PostSource.discover),
         .following: PostList(postRepository, PostSource.following),
       },
       _shownUser = _users.currentUser {
    for (final list in _lists.values) {
      list.addListener(notifyListeners);
    }
    _users.addListener(_usersChanged);
    _messages.addListener(notifyListeners);
    unawaited(posts.load());
  }

  final StoryRepository _stories;
  final UserRepository _users;
  final MessageRepository _messages;
  final Map<Feed, PostList> _lists;

  User _shownUser;
  Feed _feed = .discover;

  Feed get feed => _feed;
  User get currentUser => _users.currentUser;
  PostList get posts => _lists[_feed]!;
  int get unreadMessages => _messages.unreadCount;
  List<Story> get stories => _stories.feedStories(_feed);

  void selectFeed(Feed feed) {
    if (feed == _feed) return;
    _feed = feed;
    notifyListeners();
    unawaited(posts.load());
  }

  /// Shows the feed that a new post appears in.
  void showNewPost() {
    _feed = .discover;
    notifyListeners();
    unawaited(posts.refresh());
  }

  Future<void> refreshUnreadMessages() async {
    try {
      await _messages.refreshUnreadCount();
    } on AppException {
      // The old count stays.
    }
  }

  void _usersChanged() {
    if (identical(currentUser, _shownUser)) {
      // They followed or unfollowed someone.
      unawaited(_lists[Feed.following]!.reload());
      return;
    }
    // Their own posts show their new name and photo.
    _shownUser = currentUser;
    notifyListeners();
    for (final list in _lists.values) {
      unawaited(list.reload());
    }
  }

  @override
  void dispose() {
    _users.removeListener(_usersChanged);
    _messages.removeListener(notifyListeners);
    for (final list in _lists.values) {
      list.dispose();
    }
    super.dispose();
  }
}
