import 'package:yarn/domain/models/feed.dart';
import 'package:yarn/domain/models/story.dart';

abstract interface class StoryRepository {
  List<Story> feedStories(Feed feed);

  /// The current user's own stories.
  List<Story> get profileStories;
}
