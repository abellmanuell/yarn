import 'package:yarn/domain/models/user.dart';

class Comment {
  const Comment({required this.author, required this.age, required this.text});

  final User author;
  final String age;
  final String text;
}
