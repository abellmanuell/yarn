import 'package:flutter/foundation.dart';
import 'package:yarn/domain/models/comment.dart';
import 'package:yarn/domain/models/page.dart';
import 'package:yarn/domain/models/picked_media.dart';
import 'package:yarn/domain/models/post.dart';
import 'package:yarn/domain/models/post_source.dart';

/// The single source of truth for posts and what the current user has done to
/// them. Notifies listeners when a post changes.
abstract class PostRepository extends ChangeNotifier {
  /// Newest first.
  Future<Page<Post>> fetchPosts(PostSource source, {String? cursor});

  /// The newest known version of [post], so every view of it agrees.
  Post latest(Post post);

  /// Ids of posts deleted since signing in, for lists to leave out.
  Set<String> get deletedIds;

  /// Deletes one of the current user's posts, with its photos and videos.
  Future<void> deletePost(Post post);

  /// Sets the current user's reaction, or removes it when [emoji] is null.
  /// Shows at once, and is undone if it fails.
  Future<void> setReaction(Post post, String? emoji);

  /// Shows at once, and is undone if it fails.
  Future<void> setSaved(Post post, {required bool saved});

  /// Oldest first.
  Future<Page<Comment>> fetchComments(Post post, {String? cursor});

  Future<Comment> addComment(Post post, String text);

  /// Returns an id for [createPost].
  Future<String> uploadMedia(PickedMedia media);

  Future<Post> createPost({
    required String text,
    required List<String> mediaIds,
  });
}
