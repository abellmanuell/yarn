import 'package:material_ui/material_ui.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/widgets/avatar.dart';

/// A person in a list.
class UserTile extends StatelessWidget {
  const UserTile(
    this.user, {
    super.key,
    required this.onTap,
    this.subtitle,
    this.trailing,
  });

  final User user;
  final VoidCallback onTap;

  /// Their handle, unless something else is given.
  final Widget? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const .symmetric(horizontal: pageMargin, vertical: 10),
        child: Row(
          spacing: 12,
          children: [
            Avatar(user.avatar, size: 52),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                spacing: 3,
                children: [
                  Text(
                    user.name,
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: const TextStyle(fontSize: 16.5, fontWeight: .w600),
                  ),
                  DefaultTextStyle.merge(
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      color: YarnColors.muted,
                    ),
                    child: subtitle ?? Text(user.handle),
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
