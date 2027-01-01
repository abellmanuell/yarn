import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/domain/models/post.dart';
import 'package:yarn/domain/models/media.dart';
import 'package:yarn/ui/home/view_models/home_view_model.dart';
import 'package:yarn/ui/home/widgets/home_screen.dart';
import 'package:yarn/ui/post/view_models/post_view_model.dart';
import 'package:yarn/ui/post/widgets/post_details_screen.dart';
import 'package:yarn/ui/post/widgets/video_screen.dart';
import 'package:yarn/ui/profile/view_models/profile_view_model.dart';
import 'package:yarn/ui/profile/widgets/profile_screen.dart';

/// Every screen in the app, each paired with its view model.
abstract final class AppRoutes {
  static Widget home() => ChangeNotifierProvider(
    create: (context) => HomeViewModel(
      posts: context.read(),
      stories: context.read(),
      users: context.read(),
    ),
    child: const HomeScreen(),
  );

  static Route<void> profile() => MaterialPageRoute(
    builder: (_) => ChangeNotifierProvider(
      create: (context) => ProfileViewModel(
        posts: context.read(),
        stories: context.read(),
        users: context.read(),
      ),
      child: const ProfileScreen(),
    ),
  );

  static Route<void> postDetails(
    Post post, {
    bool writeComment = false,
    int mediaIndex = 0,
  }) => MaterialPageRoute(
    builder: (_) => ChangeNotifierProvider(
      create: (context) => PostViewModel.of(context, post),
      child: PostDetailsScreen(
        writeComment: writeComment,
        mediaIndex: mediaIndex,
      ),
    ),
  );

  static Route<void> video(Video video) => MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => VideoScreen(video),
  );
}
