import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../theme.dart';
import 'avatar.dart';
import 'photo_fan.dart';

class PostCard extends StatelessWidget {
  const PostCard(this.post, {super.key});

  final Post post;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: .antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: .circular(20),
      ),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Padding(
            padding: const .fromLTRB(18, 24, 18, 14),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                _AuthorRow(post),
                const SizedBox(height: 14),
                _MentionText(post.text),
              ],
            ),
          ),
          PhotoFan(post.photos),
        ],
      ),
    );
  }
}

class _AuthorRow extends StatelessWidget {
  const _AuthorRow(this.post);

  final Post post;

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
                      text: ' – ${post.age}',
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
      ],
    );
  }
}

/// Body text with `@name` words coloured.
class _MentionText extends StatelessWidget {
  const _MentionText(this.text);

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
