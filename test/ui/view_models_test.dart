import 'package:flutter_test/flutter_test.dart';
import 'package:yarn/data/repositories/post_repository_local.dart';
import 'package:yarn/data/repositories/story_repository_local.dart';
import 'package:yarn/data/repositories/user_repository_local.dart';
import 'package:yarn/data/services/share_service.dart';
import 'package:yarn/ui/home/view_models/home_view_model.dart';
import 'package:yarn/ui/post/view_models/post_view_model.dart';
import 'package:yarn/ui/profile/view_models/profile_view_model.dart';

void main() {
  const stories = StoryRepositoryLocal();
  const users = UserRepositoryLocal();
  late PostRepositoryLocal posts;

  setUp(() => posts = PostRepositoryLocal());
  tearDown(() => posts.dispose());

  PostViewModel postViewModel() => PostViewModel(
    post: posts.feedPosts(.discover).first,
    posts: posts,
    users: users,
    shareService: const ShareService(),
  );

  test('home swaps posts and stories with the feed', () {
    final home = HomeViewModel(posts: posts, stories: stories, users: users);
    addTearDown(home.dispose);
    var notified = 0;
    home.addListener(() => notified++);

    home.selectFeed(.discover);
    expect(notified, 0);

    home.selectFeed(.following);
    expect(notified, 1);
    expect(home.posts, posts.feedPosts(.following));
    expect(home.stories, stories.feedStories(.following));
  });

  test('profile swaps posts with the tab', () {
    final profile = ProfileViewModel(
      posts: posts,
      stories: stories,
      users: users,
    );
    addTearDown(profile.dispose);
    expect(profile.posts, posts.profilePosts);

    profile.selectTab(.mentions);
    expect(profile.posts, posts.mentions);
  });

  test('reacting replaces, and repeating removes', () {
    final post = postViewModel();
    addTearDown(post.dispose);

    post.react('🔥');
    post.react('👏');
    expect(post.reaction, '👏');
    expect(post.reactionCount, post.post.reactions + 1);

    post.toggleReaction();
    expect(post.reaction, isNull);
    post.toggleReaction();
    expect(post.reaction, PostViewModel.heart);
  });

  test('two views of a post stay in step', () {
    final card = postViewModel();
    final details = postViewModel();
    addTearDown(card.dispose);
    var notified = 0;
    card.addListener(() => notified++);

    details.toggleSaved();
    expect(card.isSaved, isTrue);
    expect(notified, 1);

    // A disposed view model no longer listens.
    details.dispose();
    card.toggleSaved();
    expect(card.isSaved, isFalse);
  });

  test('comments are trimmed and blank ones ignored', () {
    final post = postViewModel();
    addTearDown(post.dispose);
    final before = post.comments.length;

    post.addComment('   ');
    expect(post.comments, hasLength(before));

    post.addComment(' Hello ');
    expect(post.comments.last.text, 'Hello');
    expect(post.comments.last.author, users.currentUser);
  });
}
