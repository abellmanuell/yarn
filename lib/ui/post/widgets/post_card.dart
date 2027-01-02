import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/domain/models/post.dart';
import 'package:yarn/routing/app_routes.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/post/view_models/post_view_model.dart';
import 'package:yarn/ui/post/widgets/post_actions.dart';
import 'package:yarn/ui/post/widgets/post_content.dart';
import 'package:yarn/ui/post/widgets/post_media.dart';

/// A post in a feed. Tapping it opens the post's details.
class PostCard extends StatefulWidget {
  const PostCard(this.post, {super.key});

  final Post post;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  /// The photo or video swiped to.
  int _mediaIndex = 0;

  @override
  void didUpdateWidget(PostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.post.id != widget.post.id) _mediaIndex = 0;
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    return ChangeNotifierProvider(
      // A new view model when this card is reused for another post.
      key: ValueKey(post.id),
      create: (context) => PostViewModel.of(context, post),
      child: Semantics(
        button: true,
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: .circular(24),
            side: const BorderSide(color: YarnColors.divider),
          ),
          clipBehavior: .antiAlias,
          child: InkWell(
            onTap: () => _open(context),
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                Padding(
                  padding: const .fromLTRB(18, 18, 18, 14),
                  child: Column(
                    crossAxisAlignment: .start,
                    spacing: 14,
                    children: [
                      PostAuthorRow(post),
                      if (post.text.isNotEmpty) MentionText(post.text),
                    ],
                  ),
                ),
                PostMedia(
                  post.media,
                  onIndexChanged: (index) => _mediaIndex = index,
                ),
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
    Navigator.of(context).push(
      AppRoutes.postDetails(
        widget.post,
        writeComment: writeComment,
        mediaIndex: _mediaIndex,
      ),
    );
  }
}
