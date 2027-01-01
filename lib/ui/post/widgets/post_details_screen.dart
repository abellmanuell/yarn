import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/routing/app_routes.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/post/view_models/post_view_model.dart';
import 'package:yarn/ui/post/widgets/comments.dart';
import 'package:yarn/ui/post/widgets/post_actions.dart';
import 'package:yarn/ui/post/widgets/post_content.dart';
import 'package:yarn/ui/post/widgets/post_video.dart';

/// The nearest [PostViewModel]'s post in full: swipeable photos, actions and
/// comments.
class PostDetailsScreen extends StatefulWidget {
  const PostDetailsScreen({super.key, this.writeComment = false});

  /// Whether to open at the comments with the comment box focused.
  final bool writeComment;

  @override
  State<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends State<PostDetailsScreen> {
  final _scroll = ScrollController();
  final _commentFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.writeComment) _showLatestComments();
  }

  @override
  void dispose() {
    _scroll.dispose();
    _commentFocus.dispose();
    super.dispose();
  }

  void _addComment(String text) {
    context.read<PostViewModel>().addComment(text);
    _showLatestComments();
  }

  void _writeComment() {
    _commentFocus.requestFocus();
    _showLatestComments();
  }

  /// Scrolls to the end once the current changes are laid out.
  void _showLatestComments() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PostViewModel>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: .dark,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: Column(
                children: [
                  const _Header(),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scroll,
                      keyboardDismissBehavior: .onDrag,
                      padding: const .fromLTRB(10, 8, 10, 16),
                      child: _content(viewModel),
                    ),
                  ),
                  CommentComposer(
                    user: viewModel.currentUser,
                    focusNode: _commentFocus,
                    autofocus: widget.writeComment,
                    onSend: _addComment,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(PostViewModel viewModel) {
    final post = viewModel.post;
    final comments = viewModel.comments;
    const inset = EdgeInsets.symmetric(horizontal: 18);

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(20),
        side: const BorderSide(color: YarnColors.divider),
      ),
      child: Padding(
        padding: const .only(top: 24, bottom: 10),
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            Padding(padding: inset, child: PostAuthorRow(post)),
            const SizedBox(height: 14),
            Padding(padding: inset, child: MentionText(post.text)),
            if (post.video case final video?) ...[
              const SizedBox(height: 18),
              Padding(
                padding: inset,
                child: ClipRRect(
                  borderRadius: .circular(18),
                  child: PostVideo.withControls(
                    video,
                    minAspectRatio: 3 / 4,
                    onToggleFullScreen: () =>
                        Navigator.of(context).push(AppRoutes.video(video)),
                  ),
                ),
              ),
            ] else if (post.photos.isNotEmpty) ...[
              const SizedBox(height: 18),
              Padding(padding: inset, child: _PhotoPager(post.photos)),
            ],
            Padding(
              padding: const .symmetric(horizontal: 8, vertical: 4),
              child: PostActions(onComment: _writeComment),
            ),
            const Divider(
              height: 1,
              indent: 18,
              endIndent: 18,
              color: YarnColors.divider,
            ),
            const SizedBox(height: 6),
            if (comments.isEmpty)
              const Padding(
                padding: .symmetric(horizontal: 18, vertical: 14),
                child: Text(
                  'No comments yet',
                  style: TextStyle(fontSize: 15, color: YarnColors.muted),
                ),
              ),
            for (final comment in comments)
              Padding(padding: inset, child: CommentTile(comment)),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .fromLTRB(pageMargin, 12, pageMargin, 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).pop(),
            style: IconButton.styleFrom(
              backgroundColor: YarnColors.soft,
              foregroundColor: YarnColors.ink,
              fixedSize: const Size.square(44),
              tapTargetSize: .shrinkWrap,
            ),
            icon: const Icon(CupertinoIcons.chevron_back, size: 21),
          ),
          const Expanded(
            child: Text(
              'Post',
              textAlign: .center,
              style: TextStyle(fontSize: 17.5, fontWeight: .w600),
            ),
          ),
          // Balances the back button so the title stays centred.
          const SizedBox(width: 44),
        ],
      ),
    );
  }
}

/// Swipeable photos with a dot for each one.
class _PhotoPager extends StatefulWidget {
  const _PhotoPager(this.photos);

  final List<String> photos;

  @override
  State<_PhotoPager> createState() => _PhotoPagerState();
}

class _PhotoPagerState extends State<_PhotoPager> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final count = widget.photos.length;
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 3 / 4,
          child: ClipRRect(
            borderRadius: .circular(18),
            child: PageView.builder(
              itemCount: count,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (_, index) => Image.asset(
                widget.photos[index],
                fit: .cover,
                semanticLabel: 'Photo ${index + 1} of $count',
              ),
            ),
          ),
        ),
        if (count > 1) ...[
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: .center,
            children: [
              for (var i = 0; i < count; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: i == _page ? 18 : 6,
                  height: 6,
                  margin: const .symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: i == _page ? YarnColors.accent : YarnColors.divider,
                    borderRadius: .circular(3),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
