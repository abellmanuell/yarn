import 'package:flutter/foundation.dart';
import 'package:yarn/domain/models/comment.dart';
import 'package:yarn/domain/models/feed.dart';
import 'package:yarn/domain/models/post.dart';

/// The single source of truth for posts and what the current user has done to
/// them. Notifies listeners when a reaction, save or comment changes.
abstract class PostRepository extends ChangeNotifier {
  List<Post> feedPosts(Feed feed);

  /// Posts shown on the current user's profile.
  List<Post> get profilePosts;

  /// Posts that mention the current user.
  List<Post> get mentions;

  /// The current user's emoji on [post], if any.
  String? reactionTo(Post post);

  /// Everyone's reactions, including the current user's.
  int reactionCount(Post post);

  /// Sets the current user's reaction, or removes it when [emoji] is null.
  void setReaction(Post post, String? emoji);

  bool isSaved(Post post);

  void setSaved(Post post, {required bool saved});

  /// Oldest first.
  List<Comment> commentsOn(Post post);

  void addComment(Post post, Comment comment);
}
