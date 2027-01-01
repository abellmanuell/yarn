import 'package:yarn/data/repositories/post_repository.dart';
import 'package:yarn/data/services/sample_data.dart' as sample;
import 'package:yarn/domain/models/comment.dart';
import 'package:yarn/domain/models/feed.dart';
import 'package:yarn/domain/models/post.dart';

/// Serves the bundled sample posts. Changes are held in memory only, so they
/// reset when the app restarts.
class PostRepositoryLocal extends PostRepository {
  final _reactions = <String, String>{};
  final _saved = <String>{};
  final _newComments = <String, List<Comment>>{};

  @override
  List<Post> feedPosts(Feed feed) => switch (feed) {
    .discover => sample.discoverPosts,
    .following => sample.followingPosts,
  };

  @override
  List<Post> get profilePosts => sample.profilePosts;

  @override
  List<Post> get mentions => sample.profileMentions;

  @override
  String? reactionTo(Post post) => _reactions[post.id];

  @override
  int reactionCount(Post post) =>
      post.reactions + (_reactions.containsKey(post.id) ? 1 : 0);

  @override
  void setReaction(Post post, String? emoji) {
    if (emoji == null) {
      _reactions.remove(post.id);
    } else {
      _reactions[post.id] = emoji;
    }
    notifyListeners();
  }

  @override
  bool isSaved(Post post) => _saved.contains(post.id);

  @override
  void setSaved(Post post, {required bool saved}) {
    saved ? _saved.add(post.id) : _saved.remove(post.id);
    notifyListeners();
  }

  @override
  List<Comment> commentsOn(Post post) => [
    ...post.comments,
    ...?_newComments[post.id],
  ];

  @override
  void addComment(Post post, Comment comment) {
    _newComments.putIfAbsent(post.id, () => []).add(comment);
    notifyListeners();
  }
}
