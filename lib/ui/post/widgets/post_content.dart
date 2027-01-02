import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/time_ago.dart';
import 'package:yarn/domain/models/post.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/widgets/avatar.dart';

/// Author photo and name, with when the post was made.
class PostAuthorRow extends StatelessWidget {
  const PostAuthorRow(this.post, {super.key, this.trailing, this.onTap});

  final Post post;
  final Widget? trailing;

  /// Called when the author's photo or name is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final author = post.author;
    final details = Row(
      spacing: 11,
      children: [
        Avatar(author.avatar, size: 44),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            spacing: 1,
            children: [
              Text(
                author.firstName,
                maxLines: 1,
                overflow: .ellipsis,
                style: const TextStyle(fontSize: 16.5, fontWeight: .w700),
              ),
              Text(
                '${author.handle} · ${timeAgo(post.createdAt)}',
                maxLines: 1,
                overflow: .ellipsis,
                style: const TextStyle(fontSize: 14, color: YarnColors.muted),
              ),
            ],
          ),
        ),
      ],
    );
    return Row(
      children: [
        Expanded(
          child: onTap == null
              ? details
              : Semantics(
                  button: true,
                  child: GestureDetector(
                    behavior: .opaque,
                    onTap: onTap,
                    child: details,
                  ),
                ),
        ),
        if (trailing case final trailing?)
          Padding(padding: const .only(left: 9), child: trailing),
      ],
    );
  }
}

/// Body text with `@name` words coloured.
class MentionText extends StatelessWidget {
  const MentionText(this.text, {super.key, this.size = 15.5});

  final String text;
  final double size;

  static final _mention = RegExp(r'@\w+');

  @override
  Widget build(BuildContext context) {
    final spans = <TextSpan>[];
    text.splitMapJoin(
      _mention,
      onMatch: (match) {
        spans.add(
          TextSpan(
            text: match[0],
            style: const TextStyle(color: YarnColors.mention),
          ),
        );
        return '';
      },
      onNonMatch: (plain) {
        spans.add(TextSpan(text: plain));
        return '';
      },
    );
    return Text.rich(
      TextSpan(children: spans),
      style: TextStyle(fontSize: size, height: 1.42, fontWeight: .w500),
    );
  }
}
