import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/time_ago.dart';
import 'package:yarn/domain/models/comment.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/widgets/avatar.dart';
import 'package:yarn/ui/post/widgets/post_content.dart';

class CommentTile extends StatelessWidget {
  const CommentTile(this.comment, {super.key});

  final Comment comment;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: .start,
        children: [
          Avatar(comment.author.avatar, size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text.rich(
                  TextSpan(
                    text: comment.author.firstName,
                    style: const TextStyle(fontSize: 15, fontWeight: .w600),
                    children: [
                      TextSpan(
                        text: '  ${timeAgo(comment.createdAt)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: .w400,
                          color: YarnColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                MentionText(comment.text),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The comment box pinned to the bottom of a post's details.
class CommentComposer extends StatefulWidget {
  const CommentComposer({
    super.key,
    required this.user,
    required this.focusNode,
    required this.autofocus,
    required this.onSend,
  });

  /// Who is commenting.
  final User user;
  final FocusNode focusNode;
  final bool autofocus;

  /// Returns whether it was sent. If not, the text is kept.
  final Future<bool> Function(String text) onSend;

  @override
  State<CommentComposer> createState() => _CommentComposerState();
}

class _CommentComposerState extends State<CommentComposer> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  bool _sending = false;

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);
    final sent = await widget.onSend(text);
    if (!mounted) return;
    setState(() => _sending = false);
    if (sent) _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: YarnColors.divider)),
      ),
      padding: .fromLTRB(
        pageMargin,
        10,
        10,
        10 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Row(
        crossAxisAlignment: .end,
        children: [
          Padding(
            padding: const .only(bottom: 4),
            child: Avatar(widget.user.avatar, size: 36),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _text,
              focusNode: widget.focusNode,
              autofocus: widget.autofocus,
              readOnly: _sending,
              maxLength: 1000,
              minLines: 1,
              maxLines: 4,
              textCapitalization: .sentences,
              style: const TextStyle(fontSize: 15.5),
              decoration: InputDecoration(
                counterText: '',
                hintText: 'Add a comment',
                hintStyle: const TextStyle(color: YarnColors.muted),
                filled: true,
                fillColor: YarnColors.soft,
                isDense: true,
                contentPadding: const .symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: .circular(22),
                  borderSide: .none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          ValueListenableBuilder(
            valueListenable: _text,
            builder: (_, value, _) => IconButton(
              tooltip: 'Send comment',
              color: YarnColors.accent,
              disabledColor: YarnColors.muted,
              onPressed: _sending || value.text.trim().isEmpty
                  ? null
                  : () => unawaited(_send()),
              icon: const Icon(CupertinoIcons.arrow_up_circle_fill, size: 32),
              padding: .zero,
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            ),
          ),
        ],
      ),
    );
  }
}
