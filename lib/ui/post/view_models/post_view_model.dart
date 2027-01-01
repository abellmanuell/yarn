import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:yarn/data/repositories/post_repository.dart';
import 'package:yarn/data/repositories/user_repository.dart';
import 'package:yarn/data/services/share_service.dart';
import 'package:yarn/domain/models/comment.dart';
import 'package:yarn/domain/models/post.dart';
import 'package:yarn/domain/models/user.dart';

/// One post, in a feed or in full. Stays in step with every other view of the
/// same post through the shared [PostRepository].
class PostViewModel extends ChangeNotifier {
  PostViewModel({
    required this.post,
    required this._posts,
    required this._users,
    required this._shareService,
  }) {
    _posts.addListener(notifyListeners);
  }

  /// Takes the dependencies from [context].
  factory PostViewModel.of(BuildContext context, Post post) => PostViewModel(
    post: post,
    posts: context.read(),
    users: context.read(),
    shareService: context.read(),
  );

  static const heart = '❤️';
  static const emojis = [heart, '🔥', '😂', '😮', '😢', '👏'];

  final Post post;
  final PostRepository _posts;
  final UserRepository _users;
  final ShareService _shareService;

  User get currentUser => _users.currentUser;

  /// The current user's emoji, if any.
  String? get reaction => _posts.reactionTo(post);
  int get reactionCount => _posts.reactionCount(post);
  bool get isSaved => _posts.isSaved(post);

  /// Oldest first.
  List<Comment> get comments => _posts.commentsOn(post);

  /// Repeating the current emoji removes it.
  void react(String emoji) =>
      _posts.setReaction(post, emoji == reaction ? null : emoji);

  /// Adds a heart, or removes whatever reaction is there.
  void toggleReaction() => react(reaction ?? heart);

  void toggleSaved() => _posts.setSaved(post, saved: !isSaved);

  /// Blank comments are ignored.
  void addComment(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _posts.addComment(
      post,
      Comment(author: currentUser, age: 'Just now', text: trimmed),
    );
  }

  Future<void> share({required Rect origin}) => _shareService.shareText(
    '${post.author.firstName} on Yarn: ${post.text}',
    origin: origin,
  );

  @override
  void dispose() {
    _posts.removeListener(notifyListeners);
    super.dispose();
  }
}
