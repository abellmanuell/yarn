import 'package:flutter_test/flutter_test.dart';
import 'package:yarn/data/repositories/story_repository_local.dart';
import 'package:yarn/data/services/sample_data.dart';
import 'package:yarn/data/services/share_service.dart';
import 'package:yarn/domain/app_exception.dart';
import 'package:yarn/ui/core/time_ago.dart';
import 'package:yarn/ui/home/view_models/home_view_model.dart';
import 'package:yarn/ui/post/view_models/post_view_model.dart';
import 'package:yarn/ui/profile/view_models/profile_view_model.dart';

import '../support/fakes.dart';
import '../support/sample_posts.dart';

void main() {
  const stories = StoryRepositoryLocal();
  late FakePostRepository posts;
  late FakeUserRepository users;
  late FakeMessageRepository messages;

  setUp(() {
    posts = FakePostRepository();
    users = FakeUserRepository(currentUser);
    messages = FakeMessageRepository();
  });
  tearDown(() {
    posts.dispose();
    users.dispose();
    messages.dispose();
  });

  PostViewModel postViewModel() => PostViewModel(
    post: discoverPosts.first,
    posts: posts,
    users: users,
    shareService: const ShareService(),
  );

  test('home swaps posts and stories with the feed', () async {
    final home = HomeViewModel(
      postRepository: posts,
      stories: stories,
      users: users,
      messages: messages,
    );
    addTearDown(home.dispose);
    expect(home.posts.loading, isTrue);
    await pumpEventQueue();
    expect(home.posts.posts, discoverPosts);

    home.selectFeed(.following);
    await pumpEventQueue();
    expect(home.posts.posts, followingPosts);
    expect(home.stories, stories.feedStories(.following));
  });

  test('profile swaps posts with the tab', () async {
    final profile = ProfileViewModel(
      auth: FakeAuthRepository(user: currentUser),
      postRepository: posts,
      stories: stories,
      users: users,
    );
    addTearDown(profile.dispose);
    await pumpEventQueue();
    expect(profile.posts.posts, profilePosts);
    expect(profile.stats!.posts, 360);

    profile.selectTab(.mentions);
    await pumpEventQueue();
    expect(profile.posts.posts, profileMentions);
  });

  test('reacting replaces, and repeating removes', () async {
    final post = postViewModel();
    addTearDown(post.dispose);
    final before = post.reactionCount;

    await post.react('🔥');
    await post.react('👏');
    expect(post.reaction, '👏');
    expect(post.reactionCount, before + 1);

    await post.toggleReaction();
    expect(post.reaction, isNull);
    expect(post.reactionCount, before);
    await post.toggleReaction();
    expect(post.reaction, PostViewModel.heart);
  });

  test('two views of a post stay in step', () async {
    final card = postViewModel();
    final details = postViewModel();
    addTearDown(card.dispose);
    var notified = 0;
    card.addListener(() => notified++);

    await details.toggleSaved();
    expect(card.isSaved, isTrue);
    expect(notified, 1);

    // A disposed view model no longer listens.
    details.dispose();
    await card.toggleSaved();
    expect(card.isSaved, isFalse);
  });

  test('comments are trimmed and blank ones ignored', () async {
    final post = postViewModel();
    addTearDown(post.dispose);
    await post.loadDetails();
    expect(post.comments, hasLength(3));

    await post.addComment('   ');
    expect(post.comments, hasLength(3));

    await post.addComment(' Hello ');
    expect(post.comments.last.text, 'Hello');
    expect(post.comments.last.author, currentUser);
    expect(post.commentCount, 4);
  });

  test('a failed comment is reported', () async {
    final post = postViewModel();
    addTearDown(post.dispose);
    posts.offline = true;
    await expectLater(post.addComment('Hi'), throwsA(isA<AppException>()));
    expect(post.comments, isEmpty);
  });

  test('ages become dates after a week', () {
    final now = DateTime(2027, 1, 20, 12);
    String ago(Duration age) => timeAgo(now.subtract(age), now: now);
    expect(ago(const Duration(seconds: -5)), 'Just now');
    expect(ago(const Duration(minutes: 59)), '59m ago');
    expect(ago(const Duration(hours: 23)), '23h ago');
    expect(ago(const Duration(days: 6)), '6d ago');
    expect(ago(const Duration(days: 10)), '10 Jan');
    expect(ago(const Duration(days: 30)), '21 Dec 2026');
  });
}
