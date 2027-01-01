import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:yarn/data/repositories/post_repository.dart';
import 'package:yarn/data/repositories/post_repository_local.dart';
import 'package:yarn/data/repositories/story_repository.dart';
import 'package:yarn/data/repositories/story_repository_local.dart';
import 'package:yarn/data/repositories/user_repository.dart';
import 'package:yarn/data/repositories/user_repository_local.dart';
import 'package:yarn/data/services/share_service.dart';
import 'package:yarn/ui/post/view_models/video_session.dart';

/// App-wide dependencies. Choose repository implementations here.
List<SingleChildWidget> get appProviders => [
  Provider<ShareService>(create: (_) => const ShareService()),
  Provider<UserRepository>(create: (_) => const UserRepositoryLocal()),
  Provider<StoryRepository>(create: (_) => const StoryRepositoryLocal()),
  ChangeNotifierProvider<PostRepository>(create: (_) => PostRepositoryLocal()),
  ChangeNotifierProvider(create: (_) => VideoSession()),
];
