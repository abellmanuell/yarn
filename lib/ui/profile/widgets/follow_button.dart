import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/attempt.dart';
import 'package:yarn/ui/core/theme.dart';

class FollowButton extends StatelessWidget {
  const FollowButton({
    super.key,
    required this.following,
    required this.onToggle,
    this.height = 40,
  });

  final bool following;
  final Future<void> Function() onToggle;
  final double height;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => unawaited(attempt(context, onToggle)),
      style: TextButton.styleFrom(
        backgroundColor: following ? YarnColors.soft : YarnColors.accent,
        foregroundColor: following ? YarnColors.ink : YarnColors.onAccent,
        minimumSize: Size(0, height),
        padding: const .symmetric(horizontal: 18),
        shape: const StadiumBorder(),
      ),
      child: Text(following ? 'Following' : 'Follow'),
    );
  }
}
