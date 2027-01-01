import 'package:flutter/foundation.dart';
import 'package:yarn/data/repositories/post_repository.dart';
import 'package:yarn/data/repositories/story_repository.dart';
import 'package:yarn/data/repositories/user_repository.dart';
import 'package:yarn/domain/models/feed.dart';
import 'package:yarn/domain/models/post.dart';
import 'package:yarn/domain/models/story.dart';
import 'package:yarn/domain/models/user.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required this._posts,
    required this._stories,
    required this._users,
  });

  final PostRepository _posts;
  final StoryRepository _stories;
  final UserRepository _users;

  Feed _feed = .discover;

  Feed get feed => _feed;
  User get currentUser => _users.currentUser;
  List<Post> get posts => _posts.feedPosts(_feed);
  List<Story> get stories => _stories.feedStories(_feed);

  void selectFeed(Feed feed) {
    if (feed == _feed) return;
    _feed = feed;
    notifyListeners();
  }
}
