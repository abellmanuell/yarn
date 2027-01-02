import 'package:yarn/domain/models/user.dart';

/// The lists of posts the app shows.
sealed class PostSource {
  const PostSource();

  static const discover = DiscoverPosts();
  static const following = FollowingPosts();
  static const mine = MyPosts();
  static const mentions = MyMentions();
}

final class DiscoverPosts extends PostSource {
  const DiscoverPosts();
}

final class FollowingPosts extends PostSource {
  const FollowingPosts();
}

/// By the current user.
final class MyPosts extends PostSource {
  const MyPosts();
}

/// Mentioning the current user.
final class MyMentions extends PostSource {
  const MyMentions();
}

final class PostsBy extends PostSource {
  const PostsBy(this.user);

  final User user;
}

/// Containing some text.
final class PostsMatching extends PostSource {
  const PostsMatching(this.text);

  final String text;
}
