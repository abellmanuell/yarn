import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/ui/core/attempt.dart';
import 'package:yarn/ui/core/compact_count.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/post/view_models/post_view_model.dart';

/// React, comment, share and save buttons for the nearest [PostViewModel].
class PostActions extends StatelessWidget {
  const PostActions({super.key, required this.onComment});

  final VoidCallback onComment;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PostViewModel>();
    final saved = viewModel.isSaved;

    return Row(
      children: [
        const _ReactionButton(),
        _CountButton(
          icon: const Icon(
            CupertinoIcons.chat_bubble,
            size: 21,
            semanticLabel: 'Comment',
          ),
          count: viewModel.commentCount,
          onPressed: onComment,
        ),
        // A separate context, so the iPad share popover points at the button.
        Builder(
          builder: (context) => IconButton(
            tooltip: 'Share',
            color: YarnColors.ink,
            onPressed: () => unawaited(_share(context, viewModel)),
            icon: const Icon(CupertinoIcons.share, size: 21),
          ),
        ),
        const Spacer(),
        IconButton(
          tooltip: saved ? 'Remove from saved' : 'Save',
          color: saved ? YarnColors.accent : YarnColors.ink,
          onPressed: () => unawaited(attempt(context, viewModel.toggleSaved)),
          icon: _Pop(
            Icon(
              saved ? CupertinoIcons.bookmark_fill : CupertinoIcons.bookmark,
              key: ValueKey(saved),
              size: 21,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _share(BuildContext context, PostViewModel viewModel) {
    final box = context.findRenderObject()! as RenderBox;
    return viewModel.share(origin: box.localToGlobal(Offset.zero) & box.size);
  }
}

/// Tap to react with a heart, or to remove your reaction. Long-press to choose
/// another emoji.
class _ReactionButton extends StatefulWidget {
  const _ReactionButton();

  @override
  State<_ReactionButton> createState() => _ReactionButtonState();
}

class _ReactionButtonState extends State<_ReactionButton> {
  final _menu = MenuController();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PostViewModel>();
    final reaction = viewModel.reaction;

    return MenuAnchor(
      controller: _menu,
      // Opens just above the button.
      alignmentOffset: const Offset(0, -104),
      style: const MenuStyle(
        backgroundColor: WidgetStatePropertyAll(Colors.white),
        surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
        shape: WidgetStatePropertyAll(StadiumBorder()),
        padding: WidgetStatePropertyAll(.symmetric(horizontal: 6, vertical: 4)),
      ),
      menuChildren: [
        Row(
          mainAxisSize: .min,
          children: [
            for (final emoji in PostViewModel.emojis)
              IconButton(
                constraints: const BoxConstraints.tightFor(
                  width: 44,
                  height: 44,
                ),
                padding: .zero,
                isSelected: emoji == reaction,
                style: IconButton.styleFrom(
                  tapTargetSize: .shrinkWrap,
                  backgroundColor: emoji == reaction
                      ? YarnColors.brandTint
                      : null,
                ),
                onPressed: () {
                  _menu.close();
                  unawaited(attempt(context, () => viewModel.react(emoji)));
                },
                icon: Text(
                  emoji,
                  textScaler: .noScaling,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
          ],
        ),
      ],
      child: _CountButton(
        icon: _Pop(
          reaction == null
              ? const Icon(
                  CupertinoIcons.heart,
                  size: 22,
                  semanticLabel: 'React',
                )
              : Text(
                  reaction,
                  key: ValueKey(reaction),
                  semanticsLabel: 'Your reaction: $reaction',
                  textScaler: .noScaling,
                  style: const TextStyle(fontSize: 18),
                ),
        ),
        count: viewModel.reactionCount,
        onPressed: () => unawaited(attempt(context, viewModel.toggleReaction)),
        onLongPress: _menu.open,
      ),
    );
  }
}

/// Springs in when [child] is replaced by one with another key.
class _Pop extends StatelessWidget {
  const _Pop(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      reverseDuration: Duration.zero,
      switchInCurve: Curves.easeOutBack,
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: child,
    );
  }
}

class _CountButton extends StatelessWidget {
  const _CountButton({
    required this.icon,
    required this.count,
    required this.onPressed,
    this.onLongPress,
  });

  final Widget icon;
  final int count;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      style: TextButton.styleFrom(
        foregroundColor: YarnColors.ink,
        minimumSize: const Size(44, 44),
        padding: const .symmetric(horizontal: 9),
        tapTargetSize: .shrinkWrap,
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          icon,
          const SizedBox(width: 5),
          Text(
            compactCount(count),
            style: const TextStyle(fontSize: 14.5, fontWeight: .w500),
          ),
        ],
      ),
    );
  }
}
