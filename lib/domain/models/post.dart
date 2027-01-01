import 'package:yarn/domain/models/comment.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/domain/models/media.dart';

class Post {
  const Post({
    required this.id,
    required this.author,
    required this.community,
    required this.age,
    required this.text,
    this.media = const [],
    this.reactions = 0,
    this.comments = const [],
  });

  final String id;
  final User author;
  final String community;
  final String age;

  /// Body text. Words starting with `@` are shown as mentions.
  final String text;

  /// In the order they were posted.
  final List<Media> media;

  /// Reactions from other people.
  final int reactions;

  /// Oldest first.
  final List<Comment> comments;
}
