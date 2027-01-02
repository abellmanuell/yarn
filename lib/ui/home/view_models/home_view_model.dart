import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:yarn/data/repositories/post_repository.dart';
import 'package:yarn/data/repositories/story_repository.dart';
import 'package:yarn/data/repositories/user_repository.dart';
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
  }) : _lists = {
         .discover: PostList(postRepository, PostSource.discover),
         .following: PostList(postRepository, PostSource.following),
       } {
    for (final list in _lists.values) {
      list.addListener(notifyListeners);
    }
    _users.addListener(_followsChanged);
    unawaited(posts.load());
  }

  final StoryRepository _stories;
  final UserRepository _users;
  final Map<Feed, PostList> _lists;

  Feed _feed = .discover;

  Feed get feed => _feed;
  User get currentUser => _users.currentUser;
  PostList get posts => _lists[_feed]!;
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

  void _followsChanged() => unawaited(_lists[Feed.following]!.refresh());

  @override
  void dispose() {
    _users.removeListener(_followsChanged);
    for (final list in _lists.values) {
      list.dispose();
    }
    super.dispose();
  }
}
