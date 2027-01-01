class User {
  const User({required this.name, required this.handle, required this.avatar});

  final String name;
  final String handle;

  /// Asset path.
  final String avatar;

  String get firstName => name.split(' ').first;
}

class Story {
  const Story({required this.author, required this.image});

  final User author;

  /// Asset path.
  final String image;
}

class Post {
  const Post({
    required this.author,
    required this.community,
    required this.age,
    required this.text,
    required this.photos,
  });

  final User author;
  final String community;
  final String age;

  /// Body text. Words starting with `@` are shown as mentions.
  final String text;

  /// Asset paths, left to right. The fan shows up to three.
  final List<String> photos;
}
