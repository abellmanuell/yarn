import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/time_ago.dart';
import 'package:yarn/domain/models/post.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/widgets/avatar.dart';

/// Author photo and name, with where and when the post was made.
class PostAuthorRow extends StatelessWidget {
  const PostAuthorRow(this.post, {super.key, this.trailing});

  final Post post;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Avatar(post.author.avatar, size: 40),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                post.author.firstName,
                style: const TextStyle(fontSize: 17, fontWeight: .w600),
              ),
              Text.rich(
                TextSpan(
                  text: 'Posted in ${post.community}',
                  children: [
                    TextSpan(
                      text: ' – ${timeAgo(post.createdAt)}',
                      style: TextStyle(
                        color: YarnColors.muted.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
                style: const TextStyle(fontSize: 15, color: YarnColors.muted),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Body text with `@name` words coloured.
class MentionText extends StatelessWidget {
  const MentionText(this.text, {super.key});

  final String text;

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
      style: const TextStyle(fontSize: 15.5, height: 1.42, fontWeight: .w500),
    );
  }
}
