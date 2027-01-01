import 'package:yarn/data/repositories/story_repository.dart';
import 'package:yarn/data/services/sample_data.dart' as sample;
import 'package:yarn/domain/models/feed.dart';
import 'package:yarn/domain/models/story.dart';

/// Serves the bundled sample stories.
class StoryRepositoryLocal implements StoryRepository {
  const StoryRepositoryLocal();

  @override
  List<Story> feedStories(Feed feed) => switch (feed) {
    .discover => sample.discoverStories,
    .following => sample.followingStories,
  };

  @override
  List<Story> get profileStories => sample.profileStories;
}
