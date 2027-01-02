import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/domain/models/picked_media.dart';
import 'package:yarn/ui/core/attempt.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/widgets/app_text_field.dart';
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
          title: const Text(
            'New post',
            style: TextStyle(fontSize: 17.5, fontWeight: .w600),
          ),
          centerTitle: true,
          backgroundColor: YarnColors.page,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          leading: IconButton(
            tooltip: 'Close',
            onPressed: viewModel.posting
                ? null
                : () => Navigator.of(context).pop(),
            icon: const Icon(CupertinoIcons.xmark, size: 21),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: ListView(
                padding: const .all(pageMargin),
                children: [
                  TextField(
                    decoration: appFieldDecoration("What's happening?"),
                    enabled: !viewModel.posting,
                    onChanged: (text) => viewModel.text = text,
                    minLines: 4,
                    maxLines: 10,
                    maxLength: CreatePostViewModel.maxTextLength,
                    textCapitalization: .sentences,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: appFieldDecoration(
                      'Community',
                      helper: 'Such as streetlab. No spaces.',
                    ),
                    enabled: !viewModel.posting,
                    onChanged: (community) => viewModel.community = community,
                    autocorrect: false,
                    maxLength: 30,
                  ),
                  const SizedBox(height: 12),
                  _MediaRow(viewModel),
                  const SizedBox(height: 24),
                  SubmitButton(
                    label: 'Post',
                    busy: viewModel.posting,
                    onPressed: viewModel.canPost
                        ? () => unawaited(_post(context))
                        : null,
                  ),
                  if (viewModel.progress case final progress?)
                    Padding(
                      padding: const .only(top: 12),
                      child: Text(
                        progress,
                        textAlign: .center,
                        style: const TextStyle(color: YarnColors.muted),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The chosen photos and videos, and a tile for adding more.
class _MediaRow extends StatelessWidget {
  const _MediaRow(this.viewModel);

  final CreatePostViewModel viewModel;

  static const _size = 96.0;
  static final _radius = BorderRadius.circular(16);

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in viewModel.media)
          SizedBox.square(
            key: ObjectKey(item),
            dimension: _size,
            child: Stack(
              fit: .expand,
              children: [
                ClipRRect(borderRadius: _radius, child: _Preview(item)),
                if (!viewModel.posting)
                  Align(
                    alignment: .topRight,
                    child: IconButton(
                      tooltip: 'Remove',
                      onPressed: () => viewModel.removeMedia(item),
                      icon: const Icon(
                        CupertinoIcons.xmark_circle_fill,
                        color: Colors.white,
                        shadows: [Shadow(blurRadius: 6)],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (viewModel.canAddMedia)
          SizedBox.square(
            dimension: _size,
            child: IconButton(
              tooltip: 'Add photos or videos',
              onPressed: () => unawaited(_pick(context)),
              style: IconButton.styleFrom(
                backgroundColor: YarnColors.soft,
                foregroundColor: YarnColors.accent,
                shape: RoundedRectangleBorder(borderRadius: _radius),
              ),
              icon: const Icon(CupertinoIcons.photo_on_rectangle, size: 28),
            ),
          ),
      ],
    );
  }

  Future<void> _pick(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await viewModel.addMedia();
    } on PlatformException {
      // Such as a photo that is only in iCloud and can't be downloaded.
      messenger.showSnackBar(
        const SnackBar(
          content: Text("Couldn't open that. Try another photo or video."),
          behavior: .floating,
        ),
      );
    }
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
          cacheWidth: 300,
          semanticLabel: 'Photo',
          errorBuilder: (_, _, _) => background,
        ),
      },
    );
  }
}
