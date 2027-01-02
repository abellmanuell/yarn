import 'package:yarn/domain/models/user.dart';

class Comment {
  const Comment({
    required this.id,
    required this.author,
    required this.createdAt,
    required this.text,
  });

  final String id;
  final User author;
  final DateTime createdAt;
  final String text;
}
