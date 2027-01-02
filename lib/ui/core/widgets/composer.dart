import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/theme.dart';

/// A text box with a send button, pinned to the bottom of a page.
class Composer extends StatefulWidget {
  const Composer({
    super.key,
    required this.hint,
    required this.sendLabel,
    required this.maxLength,
    required this.onSend,
    this.leading,
    this.focusNode,
    this.autofocus = false,
  });

  final String hint;
  final String sendLabel;
  final int maxLength;

  /// Returns whether it was sent. If not, the text is kept.
  final FutureOr<bool> Function(String text) onSend;
  final Widget? leading;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  final _text = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    final result = widget.onSend(text);
    final bool sent;
    if (result is Future<bool>) {
      setState(() => _sending = true);
      sent = await result;
      if (!mounted) return;
      setState(() => _sending = false);
    } else {
      sent = result;
    }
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
        pageMargin,
        10 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Row(
        crossAxisAlignment: .end,
        spacing: 10,
        children: [
          if (widget.leading case final leading?)
            Padding(padding: const .only(bottom: 4), child: leading),
          Expanded(
            child: TextField(
              controller: _text,
              focusNode: widget.focusNode,
              autofocus: widget.autofocus,
              readOnly: _sending,
              maxLength: widget.maxLength,
              minLines: 1,
              maxLines: 5,
              textCapitalization: .sentences,
              style: const TextStyle(fontSize: 15.5),
              decoration: InputDecoration(
                counterText: '',
                hintText: widget.hint,
                hintStyle: const TextStyle(color: YarnColors.muted),
                filled: true,
                fillColor: YarnColors.soft,
                isDense: true,
                contentPadding: const .symmetric(horizontal: 18, vertical: 13),
                border: OutlineInputBorder(
                  borderRadius: .circular(23),
                  borderSide: .none,
                ),
              ),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: _text,
            builder: (_, value, _) {
              final ready = !_sending && value.text.trim().isNotEmpty;
              return AnimatedScale(
                scale: ready ? 1 : 0.9,
                duration: quick,
                curve: Curves.easeOutBack,
                child: IconButton.filled(
                  tooltip: widget.sendLabel,
                  onPressed: ready ? () => unawaited(_send()) : null,
                  style: IconButton.styleFrom(
                    fixedSize: const Size.square(44),
                    tapTargetSize: .shrinkWrap,
                    backgroundColor: YarnColors.accent,
                    foregroundColor: YarnColors.onAccent,
                    disabledBackgroundColor: YarnColors.soft,
                    disabledForegroundColor: YarnColors.muted,
                  ),
                  icon: const Icon(CupertinoIcons.arrow_up, size: 20),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
