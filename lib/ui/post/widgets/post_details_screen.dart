import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/routing/app_routes.dart';
import 'package:yarn/ui/core/attempt.dart';
import 'package:yarn/ui/core/widgets/avatar.dart';
import 'package:yarn/ui/core/widgets/composer.dart';
import 'package:yarn/ui/core/widgets/confirm_dialog.dart';
import 'package:yarn/ui/core/widgets/page_frame.dart';
import 'package:yarn/ui/core/widgets/soft_icon_button.dart';
import 'package:yarn/ui/post/widgets/post_list_view.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/post/view_models/post_view_model.dart';
import 'package:yarn/ui/post/widgets/comments.dart';
import 'package:yarn/ui/post/widgets/post_actions.dart';
import 'package:yarn/ui/post/widgets/post_content.dart';
import 'package:yarn/ui/post/widgets/media_pager.dart';
import 'package:yarn/ui/profile/widgets/follow_button.dart';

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
  bool _deleting = false;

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

    return PageFrame(
      title: const Text('Post'),
      trailing: viewModel.isMine && !_deleting
          ? SoftIconButton(
              icon: CupertinoIcons.ellipsis,
              tooltip: 'Post menu',
              onPressed: () => unawaited(_showMenu()),
            )
          : null,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _scroll,
              keyboardDismissBehavior: .onDrag,
              padding: const .only(top: 8, bottom: 16),
              child: _content(viewModel),
            ),
          ),
          Composer(
            hint: 'Add a comment',
            sendLabel: 'Send comment',
            maxLength: 1000,
            leading: Avatar(viewModel.currentUser.avatar, size: 36),
            focusNode: _commentFocus,
            autofocus: widget.writeComment,
            onSend: _addComment,
          ),
        ],
      ),
    );
  }

  Future<void> _showMenu() async {
    final chosen = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListTile(
          leading: const Icon(CupertinoIcons.delete),
          title: const Text('Delete post'),
          iconColor: YarnColors.danger,
          textColor: YarnColors.danger,
          onTap: () => Navigator.of(context).pop(true),
        ),
      ),
    );
    if ((chosen ?? false) && mounted) await _delete();
  }

  Future<void> _delete() async {
    final confirmed = await confirmDanger(
      context,
      icon: CupertinoIcons.delete,
      title: 'Delete this post?',
      message: "Its photos, videos and comments go too. You can't undo this.",
      action: 'Delete',
    );
    if (!confirmed || !mounted) return;
    final route = ModalRoute.of(context)!;
    final navigator = Navigator.of(context);
    setState(() => _deleting = true);
    final deleted = await attempt(
      context,
      context.read<PostViewModel>().delete,
    );
    if (!mounted) return;
    setState(() => _deleting = false);
    // The user may have gone back already.
    if (deleted && route.isCurrent) navigator.pop();
  }

  Widget _content(PostViewModel viewModel) {
    final post = viewModel.post;
    final comments = viewModel.comments;
    final following = viewModel.following;
    const inset = EdgeInsets.symmetric(horizontal: pageMargin);

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Padding(
          padding: inset,
          child: PostAuthorRow(
            post,
            onTap: () => unawaited(
              Navigator.of(context).push(AppRoutes.userProfile(post.author)),
            ),
            trailing: following == null
                ? null
                : FollowButton(
                    following: following,
                    onToggle: viewModel.toggleFollowing,
                  ),
          ),
        ),
        if (post.text.isNotEmpty)
          Padding(
            padding: const .fromLTRB(pageMargin, 16, pageMargin, 0),
            child: MentionText(post.text, size: 17),
          ),
        if (post.media.isNotEmpty)
          Padding(
            padding: const .fromLTRB(pageMargin, 18, pageMargin, 0),
            child: MediaPager(post.media, initialIndex: widget.mediaIndex),
          ),
        Padding(
          padding: const .symmetric(horizontal: 7, vertical: 8),
          child: PostActions(onComment: _writeComment),
        ),
        const Divider(height: 1, color: YarnColors.divider),
        const Padding(
          padding: .fromLTRB(pageMargin, 18, pageMargin, 8),
          child: Text(
            'Comments',
            style: TextStyle(fontSize: 17, fontWeight: .w700),
          ),
        ),
        if (comments.isEmpty &&
            !viewModel.loadingComments &&
            viewModel.commentsError == null)
          const Padding(
            padding: .symmetric(horizontal: pageMargin, vertical: 8),
            child: Text(
              'No comments yet. Be the first!',
              style: TextStyle(fontSize: 15, color: YarnColors.muted),
            ),
          ),
        for (final comment in comments)
          Padding(padding: inset, child: CommentTile(comment)),
        if (viewModel.loadingComments)
          const LoadProgress()
        else if (viewModel.commentsError case final error?)
          LoadProblem(error, onRetry: () => unawaited(viewModel.loadComments()))
        else if (viewModel.hasMoreComments)
          TextButton(
            onPressed: () => unawaited(viewModel.loadComments()),
            child: const Text('Show more comments'),
          ),
      ],
    );
  }
}
