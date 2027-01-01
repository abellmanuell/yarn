import 'package:yarn/domain/models/user.dart';

class Story {
  const Story({required this.author, required this.image});

  final User author;

  /// Asset path.
  final String image;
}
