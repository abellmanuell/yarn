import 'dart:async';
import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/domain/models/picked_media.dart';
import 'package:yarn/ui/core/attempt.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/widgets/avatar.dart';
import 'package:yarn/ui/create/view_models/create_post_view_model.dart';

/// Writes a new post. Closes with `true` once it's posted.
class CreatePostScreen extends StatelessWidget {
  const CreatePostScreen({super.key});

  Future<void> _post(BuildContext context) async {
    final navigator = Navigator.of(context);
    FocusScope.of(context).unfocus();
    final posted = await attempt(
      context,
      context.read<CreatePostViewModel>().post,
    );
    if (posted && navigator.mounted) navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CreatePostViewModel>();

    return PopScope(
      // Leaving would lose an upload that's under way.
      canPop: !viewModel.posting,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('New post'),
          leading: IconButton(
            tooltip: 'Close',
            onPressed: viewModel.posting
                ? null
                : () => Navigator.of(context).pop(),
            icon: const Icon(CupertinoIcons.xmark, size: 21),
          ),
          actions: [
            Padding(
              padding: const .only(right: 12),
              child: FilledButton(
                onPressed: viewModel.canPost
                    ? () => unawaited(_post(context))
                    : null,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(72, 38),
                  padding: const .symmetric(horizontal: 18),
                  tapTargetSize: .shrinkWrap,
                ),
                child: const Text('Post'),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: Column(
                children: [
                  _Progress(viewModel.progress),
                  Expanded(
                    child: ListView(
                      padding: const .symmetric(vertical: 12),
                      children: [
                        _Writing(viewModel),
                        if (viewModel.media.isNotEmpty) _MediaRow(viewModel),
                      ],
                    ),
                  ),
                  _Toolbar(viewModel),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How the upload is going, or nothing.
class _Progress extends StatelessWidget {
  const _Progress(this.progress);

  final String? progress;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: quick,
      alignment: .topCenter,
      child: switch (progress) {
        null => const SizedBox(width: .infinity),
        final progress => Column(
          children: [
            const LinearProgressIndicator(
              minHeight: 3,
              backgroundColor: YarnColors.soft,
            ),
            Padding(
              padding: const .only(top: 10),
              child: Text(
                progress,
                style: const TextStyle(fontSize: 14, color: YarnColors.muted),
              ),
            ),
          ],
        ),
      },
    );
  }
}

/// The author, and what they're writing.
class _Writing extends StatelessWidget {
  const _Writing(this.viewModel);

  final CreatePostViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final author = viewModel.author;
    return Padding(
      padding: const .symmetric(horizontal: pageMargin),
      child: Row(
        crossAxisAlignment: .start,
        spacing: 12,
        children: [
          Avatar(author.avatar, size: 44),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  author.firstName,
                  style: const TextStyle(fontSize: 16.5, fontWeight: .w700),
                ),
                TextField(
                  autofocus: true,
                  enabled: !viewModel.posting,
                  onChanged: (text) => viewModel.text = text,
                  minLines: 3,
                  maxLines: null,
                  maxLength: CreatePostViewModel.maxTextLength,
                  textCapitalization: .sentences,
                  style: const TextStyle(fontSize: 18, height: 1.4),
                  decoration: const InputDecoration(
                    hintText: "What's happening?",
                    hintStyle: TextStyle(color: YarnColors.muted),
                    border: .none,
                    isDense: true,
                    contentPadding: .symmetric(vertical: 6),
                    // The toolbar has one.
                    counterText: '',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Stays above the keyboard.
class _Toolbar extends StatelessWidget {
  const _Toolbar(this.viewModel);

  final CreatePostViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final CreatePostViewModel(:media, :canAddMedia, :text) = viewModel;
    return Container(
      padding: const .fromLTRB(pageMargin, 8, pageMargin, 8),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: YarnColors.divider)),
      ),
      child: Row(
        spacing: 12,
        children: [
          IconButton(
            tooltip: 'Add photos or videos',
            onPressed: canAddMedia
                ? () => unawaited(attemptPick(context, viewModel.addMedia))
                : null,
            style: IconButton.styleFrom(
              backgroundColor: YarnColors.brandTint,
              foregroundColor: YarnColors.accent,
              disabledBackgroundColor: YarnColors.soft,
              fixedSize: const Size.square(44),
            ),
            icon: const Icon(CupertinoIcons.photo_on_rectangle, size: 22),
          ),
          Expanded(
            child: Text(
              media.isEmpty
                  ? 'Photos and videos'
                  : '${media.length} of ${CreatePostViewModel.maxMedia} added',
              maxLines: 1,
              overflow: .ellipsis,
              style: const TextStyle(fontSize: 14.5, color: YarnColors.muted),
            ),
          ),
          Text(
            '${CreatePostViewModel.maxTextLength - text.characters.length}',
            semanticsLabel:
                '${CreatePostViewModel.maxTextLength - text.characters.length}'
                ' characters left',
            style: const TextStyle(fontSize: 14, color: YarnColors.muted),
          ),
        ],
      ),
    );
  }
}

/// The chosen photos and videos, in order.
class _MediaRow extends StatelessWidget {
  const _MediaRow(this.viewModel);

  final CreatePostViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 210,
      margin: const .only(top: 16),
      child: ListView.separated(
        scrollDirection: .horizontal,
        padding: const .symmetric(horizontal: pageMargin),
        itemCount: viewModel.media.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, index) {
          final item = viewModel.media[index];
          return SizedBox(
            key: ObjectKey(item),
            width: 158,
            child: Stack(
              fit: .expand,
              children: [
                ClipRRect(borderRadius: .circular(20), child: _Preview(item)),
                if (!viewModel.posting)
                  Align(
                    alignment: .topRight,
                    child: IconButton(
                      tooltip: 'Remove',
                      onPressed: () => viewModel.removeMedia(item),
                      icon: const CircleAvatar(
                        radius: 14,
                        backgroundColor: Colors.black54,
                        child: Icon(
                          CupertinoIcons.xmark,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Preview extends StatefulWidget {
  const _Preview(this.item);

  final PickedMedia item;

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  Future<Uint8List>? _bytes;

  @override
  void initState() {
    super.initState();
    if (!widget.item.isVideo) _bytes = widget.item.readAsBytes();
  }

  @override
  Widget build(BuildContext context) {
    const background = ColoredBox(color: YarnColors.brandTint);
    if (widget.item.isVideo) {
      return const Stack(
        fit: .expand,
        children: [
          background,
          Icon(
            CupertinoIcons.videocam_fill,
            color: YarnColors.accent,
            size: 32,
            semanticLabel: 'Video',
          ),
        ],
      );
    }
    return FutureBuilder(
      future: _bytes,
      builder: (_, snapshot) => switch (snapshot.data) {
        null => background,
        final bytes => Image.memory(
          bytes,
          fit: .cover,
          cacheWidth: 500,
          semanticLabel: 'Photo',
          errorBuilder: (_, _, _) => background,
        ),
      },
    );
  }
}
