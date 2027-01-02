import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/compact_count.dart';
import 'package:yarn/ui/core/theme.dart';

/// How many messages are unread, in a green pill.
class UnreadBadge extends StatelessWidget {
  const UnreadBadge(this.count, {super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$count unread',
      excludeSemantics: true,
      child: Container(
        height: 20,
        constraints: const BoxConstraints(minWidth: 20),
        padding: const .symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: YarnColors.accent,
          borderRadius: .circular(10),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            compactCount(count),
            textScaler: .noScaling,
            style: const TextStyle(
              fontSize: 12,
              height: 1,
              fontWeight: .w700,
              color: YarnColors.onAccent,
            ),
          ),
        ),
      ),
    );
  }
}
