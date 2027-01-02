import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/theme.dart';

/// Fills a page that has nothing to show yet.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const .all(36),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: YarnColors.brandTint,
                shape: .circle,
              ),
              child: Icon(icon, size: 30, color: YarnColors.accent),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: .center,
              style: const TextStyle(fontSize: 18.5, fontWeight: .w700),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: .center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
                color: YarnColors.muted,
              ),
            ),
            if (action case final action?) ...[
              const SizedBox(height: 20),
              action,
            ],
          ],
        ),
      ),
    );
  }
}
