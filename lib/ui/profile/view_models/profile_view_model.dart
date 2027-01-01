import 'package:flutter/foundation.dart';
import 'package:yarn/data/repositories/post_repository.dart';
import 'package:yarn/data/repositories/story_repository.dart';
import 'package:yarn/data/repositories/user_repository.dart';
import 'package:yarn/domain/models/post.dart';
import 'package:yarn/domain/models/profile_stats.dart';
import 'package:yarn/domain/models/story.dart';
import 'package:yarn/domain/models/user.dart';

enum ProfileTab { posts, mentions }

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required this._posts,
    required this._stories,
    required this._users,
  });

  final PostRepository _posts;
  final StoryRepository _stories;
  final UserRepository _users;

  ProfileTab _tab = .posts;

  ProfileTab get tab => _tab;
  User get user => _users.currentUser;
  ProfileStats get stats => _users.currentUserStats;
  List<Story> get stories => _stories.profileStories;
  List<Post> get posts => switch (_tab) {
    .posts => _posts.profilePosts,
    .mentions => _posts.mentions,
  };

  void selectTab(ProfileTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
  }
}
