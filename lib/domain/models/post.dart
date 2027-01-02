import 'package:yarn/domain/models/media.dart';
import 'package:yarn/domain/models/user.dart';

/// A post as the current user sees it.
class Post {
  const Post({
    required this.id,
    required this.author,
    required this.community,
    required this.createdAt,
    required this.text,
    this.media = const [],
    this.reactionCount = 0,
    this.commentCount = 0,
    this.myReaction,
    this.saved = false,
  });

  final String id;
  final User author;
  final String community;
  final DateTime createdAt;

  /// Body text. Words starting with `@` are shown as mentions.
  final String text;

  /// In the order they were posted.
  final List<Media> media;

  /// Everyone's reactions, including the current user's.
  final int reactionCount;
  final int commentCount;

  /// The current user's emoji, if any.
  final String? myReaction;

  /// Whether the current user saved it.
  final bool saved;

  /// Changes the current user's reaction, or removes it when [emoji] is null.
  Post withReaction(String? emoji) => _copy(
    myReaction: emoji,
    reactionCount:
        reactionCount + (emoji == null ? 0 : 1) - (myReaction == null ? 0 : 1),
  );

  Post withSaved(bool saved) => _copy(myReaction: myReaction, saved: saved);

  Post withCommentCount(int count) =>
      _copy(myReaction: myReaction, commentCount: count);

  Post _copy({
    required String? myReaction,
    int? reactionCount,
    int? commentCount,
    bool? saved,
  }) => Post(
    id: id,
    author: author,
    community: community,
    createdAt: createdAt,
    text: text,
    media: media,
    myReaction: myReaction,
    reactionCount: reactionCount ?? this.reactionCount,
    commentCount: commentCount ?? this.commentCount,
    saved: saved ?? this.saved,
  );
}
