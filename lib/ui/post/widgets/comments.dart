import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/time_ago.dart';
import 'package:yarn/domain/models/comment.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/widgets/avatar.dart';
import 'package:yarn/ui/post/widgets/post_content.dart';

class CommentTile extends StatelessWidget {
  const CommentTile(this.comment, {super.key});

  final Comment comment;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: .start,
        children: [
          Avatar(comment.author.avatar, size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const .fromLTRB(14, 10, 14, 12),
              decoration: const BoxDecoration(
                color: YarnColors.soft,
                borderRadius: .only(
                  topLeft: .circular(6),
                  topRight: .circular(20),
                  bottomLeft: .circular(20),
                  bottomRight: .circular(20),
                ),
              ),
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
                  MentionText(comment.text, size: 15),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
