import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yarn/config/dependencies.dart';
import 'package:yarn/data/repositories/auth_repository.dart';
import 'package:yarn/data/repositories/post_repository.dart';
import 'package:yarn/data/repositories/user_repository.dart';
import 'package:yarn/data/services/media_picker_service.dart';
import 'package:yarn/data/services/sample_data.dart' as sample;
import 'package:yarn/domain/app_exception.dart';
import 'package:yarn/domain/models/comment.dart';
import 'package:yarn/domain/models/page.dart';
import 'package:yarn/domain/models/picked_media.dart';
import 'package:yarn/domain/models/post.dart';
import 'package:yarn/domain/models/post_source.dart';
import 'package:yarn/domain/models/profile_stats.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/main.dart';

import 'sample_posts.dart';

/// Shows the app with sample data, signed in unless [auth] says otherwise.
Future<void> pumpYarn(
  WidgetTester tester, {
  FakeAuthRepository? auth,
  FakePostRepository? posts,
  MediaPickerService mediaPicker = const FakeMediaPicker([]),
}) async {
  await tester.pumpWidget(
    YarnApp(
      Dependencies(
        auth: auth ?? FakeAuthRepository(user: sample.currentUser),
        users: FakeUserRepository.new,
        posts: (_) => posts ?? FakePostRepository(),
        mediaPicker: mediaPicker,
      ),
    ),
  );
  // The first posts arrive.
  await tester.pump();
}

class FakeAuthRepository extends AuthRepository {
  FakeAuthRepository({this._user});

  User? _user;

  /// The only password that works.
  static const password = 'correct horse';

  @override
  User? get currentUser => _user;

  @override
  Future<void> signIn({required String email, required String password}) async {
    if (password != FakeAuthRepository.password) {
      throw const AppException('Wrong email or password');
    }
    _user = sample.currentUser;
    notifyListeners();
  }

  @override
  Future<void> signUp({
    required String name,
    required String handle,
    required String email,
    required String password,
  }) async {
    _user = User(id: handle, name: name, handle: '@$handle');
    notifyListeners();
  }

  @override
  Future<void> signOut() async {
    _user = null;
    notifyListeners();
  }
}

class FakeUserRepository extends UserRepository {
  FakeUserRepository(this.currentUser);

  @override
  User currentUser;

  /// The handle somebody else has.
  static const takenHandle = '@taken';

  @override
  Future<void> updateProfile({
    required String name,
    required String handle,
  }) async {
    if (handle == takenHandle) {
      throw const AppException('That handle is taken');
    }
    _change(name: name, handle: handle, avatar: currentUser.avatar);
  }

  @override
  Future<void> setPhoto(PickedMedia? photo) async => _change(
    name: currentUser.name,
    handle: currentUser.handle,
    avatar: (photo as AssetMedia?)?.asset,
  );

  void _change({
    required String name,
    required String handle,
    required String? avatar,
  }) {
    currentUser = User(
      id: currentUser.id,
      name: name,
      handle: handle,
      avatar: avatar,
    );
    notifyListeners();
  }

  final _following = <String>{};

  @override
  Future<ProfileStats> fetchStats() async =>
      const ProfileStats(posts: 360, followers: 160000, following: 140000);

  @override
  Future<bool> isFollowing(User user) async => _following.contains(user.id);

  @override
  Future<void> setFollowing(User user, {required bool following}) async {
    following ? _following.add(user.id) : _following.remove(user.id);
    notifyListeners();
  }
}

class FakePostRepository extends PostRepository {
  final _latest = <String, Post>{};
  final _created = <Post>[];
  final _comments = {
    for (final MapEntry(:key, :value) in sampleComments.entries)
      key: [...value],
  };

  /// While true, every request fails.
  bool offline = false;
  bool failCreating = false;
  final uploads = <PickedMedia>[];

  void _connect() {
    if (offline) throw const AppException.offline();
  }

  @override
  Future<Page<Post>> fetchPosts(PostSource source, {String? cursor}) async {
    _connect();
    return Page(switch (source) {
      .discover => [..._created, ...discoverPosts],
      .following => followingPosts,
      .mine => profilePosts,
      .mentions => profileMentions,
    });
  }

  @override
  Post latest(Post post) => _latest[post.id] ?? post;

  void _update(Post post) {
    _latest[post.id] = post;
    notifyListeners();
  }

  @override
  Future<void> setReaction(Post post, String? emoji) async {
    _connect();
    _update(latest(post).withReaction(emoji));
  }

  @override
  Future<void> setSaved(Post post, {required bool saved}) async {
    _connect();
    _update(latest(post).withSaved(saved));
  }

  @override
  Future<Page<Comment>> fetchComments(Post post, {String? cursor}) async {
    _connect();
    return Page([...?_comments[post.id]]);
  }

  @override
  Future<Comment> addComment(Post post, String text) async {
    _connect();
    final comments = _comments.putIfAbsent(post.id, () => []);
    final comment = Comment(
      id: '${post.id}-${comments.length + 1}',
      author: sample.currentUser,
      createdAt: DateTime.now(),
      text: text,
    );
    comments.add(comment);
    _update(latest(post).withCommentCount(comments.length));
    return comment;
  }

  @override
  Future<String> uploadMedia(PickedMedia media) async {
    _connect();
    uploads.add(media);
    return 'media-${uploads.length}';
  }

  @override
  Future<Post> createPost({
    required String community,
    required String text,
    required List<String> mediaIds,
  }) async {
    _connect();
    if (failCreating) throw const AppException.unexpected();
    final post = Post(
      id: 'created-${_created.length}',
      author: sample.currentUser,
      community: community,
      createdAt: DateTime.now(),
      text: text,
    );
    _created.insert(0, post);
    return post;
  }
}

class FakeMediaPicker implements MediaPickerService {
  const FakeMediaPicker(this.files);

  final List<PickedMedia> files;

  @override
  Future<PickedMedia?> pickPhoto() async => files.firstOrNull;

  @override
  Future<List<PickedMedia>> pick({required int limit}) async =>
      files.take(limit).toList();
}

/// A bundled file standing in for one from the photo library.
class AssetMedia implements PickedMedia {
  const AssetMedia(this.asset);

  final String asset;

  @override
  bool get isVideo => asset.endsWith('.mp4');

  @override
  Future<Uint8List> readAsBytes() async =>
      (await rootBundle.load(asset)).buffer.asUint8List();

  @override
  Future<int> length() async => (await readAsBytes()).length;

  @override
  Stream<List<int>> openRead() => Stream.fromFuture(readAsBytes());
}
