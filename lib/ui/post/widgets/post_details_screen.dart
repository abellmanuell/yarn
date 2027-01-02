import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/ui/core/attempt.dart';
import 'package:yarn/ui/post/widgets/post_list_view.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/post/view_models/post_view_model.dart';
import 'package:yarn/ui/post/widgets/comments.dart';
import 'package:yarn/ui/post/widgets/post_actions.dart';
import 'package:yarn/ui/post/widgets/post_content.dart';
import 'package:yarn/ui/post/widgets/media_pager.dart';

/// The nearest [PostViewModel]'s post in full: swipeable media, actions and
/// comments.
class PostDetailsScreen extends StatefulWidget {
  const PostDetailsScreen({
    super.key,
    this.writeComment = false,
    this.mediaIndex = 0,
  });

  /// Whether to open at the comments with the comment box focused.
  final bool writeComment;

  /// Which photo or video to open at.
  final int mediaIndex;

  @override
  State<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends State<PostDetailsScreen> {
  final _scroll = ScrollController();
  final _commentFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.writeComment) _showCommentsOnceLoaded();
  }

  void _showCommentsOnceLoaded() {
    final viewModel = context.read<PostViewModel>();
    void check() {
      if (viewModel.loadingComments) return;
      viewModel.removeListener(check);
      if (mounted) _showLatestComments();
    }

    viewModel.addListener(check);
    check();
  }

  @override
  void dispose() {
    _scroll.dispose();
    _commentFocus.dispose();
    super.dispose();
  }

  Future<bool> _addComment(String text) async {
    final viewModel = context.read<PostViewModel>();
    final sent = await attempt(context, () => viewModel.addComment(text));
    if (sent && mounted) _showLatestComments();
    return sent;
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

  Widget? _followButton(PostViewModel viewModel) {
    final following = viewModel.following;
    if (following == null) return null;
    return TextButton(
      onPressed: () => unawaited(attempt(context, viewModel.toggleFollowing)),
      style: TextButton.styleFrom(
        backgroundColor: following ? YarnColors.soft : YarnColors.accent,
        foregroundColor: following ? YarnColors.ink : YarnColors.onAccent,
        shape: const StadiumBorder(),
      ),
      child: Text(following ? 'Following' : 'Follow'),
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
            Padding(
              padding: inset,
              child: PostAuthorRow(post, trailing: _followButton(viewModel)),
            ),
            const SizedBox(height: 14),
            Padding(padding: inset, child: MentionText(post.text)),
            if (post.media.isNotEmpty) ...[
              const SizedBox(height: 18),
              Padding(
                padding: inset,
                child: MediaPager(post.media, initialIndex: widget.mediaIndex),
              ),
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
            if (comments.isEmpty &&
                !viewModel.loadingComments &&
                viewModel.commentsError == null)
              const Padding(
                padding: .symmetric(horizontal: 18, vertical: 14),
                child: Text(
                  'No comments yet',
                  style: TextStyle(fontSize: 15, color: YarnColors.muted),
                ),
              ),
            for (final comment in comments)
              Padding(padding: inset, child: CommentTile(comment)),
            if (viewModel.loadingComments)
              const LoadProgress()
            else if (viewModel.commentsError case final error?)
              LoadProblem(
                error,
                onRetry: () => unawaited(viewModel.loadComments()),
              )
            else if (viewModel.hasMoreComments)
              TextButton(
                onPressed: () => unawaited(viewModel.loadComments()),
                child: const Text('Show more comments'),
              ),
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
