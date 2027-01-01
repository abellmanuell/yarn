import 'package:yarn/domain/models/comment.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/domain/models/video.dart';

class Post {
  const Post({
    required this.id,
    required this.author,
    required this.community,
    required this.age,
    required this.text,
    this.photos = const [],
    this.video,
    this.reactions = 0,
    this.comments = const [],
  });

  final String id;
  final User author;
  final String community;
  final String age;

  /// Body text. Words starting with `@` are shown as mentions.
  final String text;

  /// Asset paths, left to right. The fan shows up to three.
  final List<String> photos;

  /// Shown instead of [photos] when set.
  final Video? video;

  /// Reactions from other people.
  final int reactions;

  /// Oldest first.
  final List<Comment> comments;
}
