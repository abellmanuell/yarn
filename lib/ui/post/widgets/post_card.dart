import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/domain/models/post.dart';
import 'package:yarn/routing/app_routes.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/post/view_models/post_view_model.dart';
import 'package:yarn/ui/post/widgets/photo_fan.dart';
import 'package:yarn/ui/post/widgets/post_actions.dart';
import 'package:yarn/ui/post/widgets/post_content.dart';
import 'package:yarn/ui/post/widgets/post_video.dart';

/// A post in a feed. Tapping it opens the post's details.
class PostCard extends StatelessWidget {
  const PostCard(this.post, {super.key});

  final Post post;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // A new view model when this card is reused for another post.
      key: ValueKey(post.id),
      create: (context) => PostViewModel.of(context, post),
      child: Semantics(
        button: true,
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: .circular(20),
            side: const BorderSide(color: YarnColors.divider),
          ),
          clipBehavior: .antiAlias,
          child: InkWell(
            onTap: () => _open(context),
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                Padding(
                  padding: const .fromLTRB(18, 24, 18, 14),
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      PostAuthorRow(post),
                      const SizedBox(height: 14),
                      MentionText(post.text),
                    ],
                  ),
                ),
                if (post.video case final video?)
                  Padding(
                    padding: const .fromLTRB(18, 4, 18, 4),
                    child: ClipRRect(
                      borderRadius: .circular(18),
                      child: PostVideo(video, minAspectRatio: 4 / 5),
                    ),
                  )
                else
                  PhotoFan(post.photos),
                Padding(
                  padding: const .symmetric(horizontal: 8, vertical: 4),
                  child: PostActions(
                    onComment: () => _open(context, writeComment: true),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, {bool writeComment = false}) {
    Navigator.of(context)
        .push(AppRoutes.postDetails(post, writeComment: writeComment));
  }
}
