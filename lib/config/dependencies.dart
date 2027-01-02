import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:yarn/data/repositories/auth_repository.dart';
import 'package:yarn/data/repositories/auth_repository_remote.dart';
import 'package:yarn/data/repositories/message_repository.dart';
import 'package:yarn/data/repositories/message_repository_remote.dart';
import 'package:yarn/data/repositories/post_repository.dart';
import 'package:yarn/data/repositories/post_repository_remote.dart';
import 'package:yarn/data/repositories/story_repository.dart';
import 'package:yarn/data/repositories/story_repository_local.dart';
import 'package:yarn/data/repositories/user_repository.dart';
import 'package:yarn/data/repositories/user_repository_remote.dart';
import 'package:yarn/data/services/api_client.dart';
import 'package:yarn/data/services/media_picker_service.dart';
import 'package:yarn/data/services/session_store.dart';
import 'package:yarn/data/services/share_service.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/ui/post/view_models/video_session.dart';

/// Where the server is. Set it with `--dart-define=API_URL=https://...`.
const _apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://localhost:4000',
);

/// App-wide dependencies. Choose repository implementations here.
class Dependencies {
  const Dependencies({
    required this.auth,
    required this.users,
    required this.posts,
    required this.messages,
    this.stories = const StoryRepositoryLocal(),
    this.mediaPicker = const MediaPickerService(),
  });

  /// Uses the Yarn server, and signs back in if there's a saved session.
  static Future<Dependencies> remote({
    String apiUrl = _apiUrl,
    SessionStore store = const SessionStore(),
    MediaPickerService mediaPicker = const MediaPickerService(),
  }) async {
    final api = ApiClient(baseUrl: apiUrl);
    final auth = AuthRepositoryRemote(api: api, store: store);
    await auth.restore();
    return Dependencies(
      auth: auth,
      users: (user) => UserRepositoryRemote(
        api: api,
        currentUser: user,
        onUserChanged: auth.rememberUser,
      ),
      posts: (user) => PostRepositoryRemote(
        api: api,
        currentUser: () => auth.currentUser ?? user,
      ),
      messages: (_) => MessageRepositoryRemote(api: api),
      mediaPicker: mediaPicker,
    );
  }

  final AuthRepository auth;

  // Made for each signed-in user, so nothing carries over between accounts.
  final UserRepository Function(User user) users;
  final PostRepository Function(User user) posts;
  final MessageRepository Function(User user) messages;

  final StoryRepository stories;
  final MediaPickerService mediaPicker;

  List<SingleChildWidget> get appProviders => [
    ChangeNotifierProvider.value(value: auth),
  ];

  List<SingleChildWidget> sessionProviders(User user) => [
    Provider<ShareService>(create: (_) => const ShareService()),
    Provider.value(value: mediaPicker),
    Provider.value(value: stories),
    ChangeNotifierProvider(create: (_) => users(user)),
    ChangeNotifierProvider(create: (_) => posts(user)),
    ChangeNotifierProvider(create: (_) => messages(user)),
    ChangeNotifierProvider(create: (_) => VideoSession()),
  ];
}
