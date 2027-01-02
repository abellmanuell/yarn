import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:yarn/data/repositories/post_repository.dart';
import 'package:yarn/data/repositories/user_repository.dart';
import 'package:yarn/data/services/share_service.dart';
import 'package:yarn/domain/app_exception.dart';
import 'package:yarn/domain/models/comment.dart';
import 'package:yarn/domain/models/post.dart';
import 'package:yarn/domain/models/user.dart';

/// One post, in a feed or in full. Stays in step with every other view of the
/// same post through the shared [PostRepository].
class PostViewModel extends ChangeNotifier {
  PostViewModel({
    required this._post,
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

  final Post _post;
  final PostRepository _posts;
  final UserRepository _users;
  final ShareService _shareService;

  List<Comment> _comments = const [];
  String? _nextComments;
  bool _loadingComments = false;
  String? _commentsError;
  bool? _following;
  bool _disposed = false;

  Post get post => _posts.latest(_post);
  User get currentUser => _users.currentUser;

  bool get isMine => post.author.id == currentUser.id;

  /// The current user's emoji, if any.
  String? get reaction => post.myReaction;
  int get reactionCount => post.reactionCount;
  bool get isSaved => post.saved;
  int get commentCount => post.commentCount;

  /// Those loaded so far, oldest first. See [loadDetails].
  List<Comment> get comments => _comments;
  bool get loadingComments => _loadingComments;
  bool get hasMoreComments => _nextComments != null;

  /// Why the comments didn't load, if they didn't.
  String? get commentsError => _commentsError;

  /// Whether the current user follows the author. Null if it's their own post,
  /// or not known yet.
  bool? get following => _following;

  /// Loads what only the full view shows.
  Future<void> loadDetails() => (loadComments(), _loadFollowing()).wait;

  /// Loads the first comments, or the next ones.
  Future<void> loadComments() async {
    if (_loadingComments) return;
    _loadingComments = true;
    _commentsError = null;
    notifyListeners();
    try {
      final page = await _posts.fetchComments(post, cursor: _nextComments);
      // A comment the user just added may be in this page too.
      final ids = {for (final comment in page.items) comment.id};
      _comments = [
        ..._comments.where((comment) => !ids.contains(comment.id)),
        ...page.items,
      ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      _nextComments = page.nextCursor;
    } on AppException catch (error) {
      _commentsError = error.message;
    }
    _loadingComments = false;
    if (!_disposed) notifyListeners();
  }

  Future<void> _loadFollowing() async {
    final author = post.author;
    if (isMine) return;
    try {
      _following = await _users.isFollowing(author);
      if (!_disposed) notifyListeners();
    } on AppException {
      // The button stays hidden.
    }
  }

  Future<void> toggleFollowing() async {
    final before = _following;
    if (before == null) return;
    _following = !before;
    notifyListeners();
    try {
      await _users.setFollowing(post.author, following: !before);
    } on AppException {
      _following = before;
      if (!_disposed) notifyListeners();
      rethrow;
    }
  }

  /// Repeating the current emoji removes it.
  Future<void> react(String emoji) =>
      _posts.setReaction(post, emoji == reaction ? null : emoji);

  /// Adds a heart, or removes whatever reaction is there.
  Future<void> toggleReaction() => react(reaction ?? heart);

  Future<void> toggleSaved() => _posts.setSaved(post, saved: !isSaved);

  /// Blank comments are ignored.
  Future<void> addComment(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final comment = await _posts.addComment(post, trimmed);
    if (_disposed) return;
    _comments = [..._comments, comment];
    notifyListeners();
  }

  Future<void> delete() => _posts.deletePost(post);

  Future<void> share({required Rect origin}) => _shareService.shareText(
    '${post.author.firstName} on Yarn: ${post.text}',
    origin: origin,
  );

  @override
  void dispose() {
    _disposed = true;
    _posts.removeListener(notifyListeners);
    super.dispose();
  }
}
