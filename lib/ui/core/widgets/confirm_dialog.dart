import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/theme.dart';

/// Asks before doing something that can't be undone. Returns whether to go
/// ahead.
Future<bool> confirmDanger(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  required String action,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black38,
    builder: (_) => _ConfirmDialog(icon, title, message, action),
  );
  return confirmed ?? false;
}

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog(this.icon, this.title, this.message, this.action);

  final IconData icon;
  final String title;
  final String message;
  final String action;

  @override
  Widget build(BuildContext context) {
    Widget button(String label, Color background, Color color, bool result) =>
        Expanded(
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(result),
            style: TextButton.styleFrom(
              backgroundColor: background,
              foregroundColor: color,
              minimumSize: const Size.fromHeight(50),
              padding: const .symmetric(horizontal: 8),
              shape: const StadiumBorder(),
            ),
            child: Text(label),
          ),
        );

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: SingleChildScrollView(
          padding: const .fromLTRB(22, 28, 22, 22),
          child: Column(
            mainAxisSize: .min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: YarnColors.dangerTint,
                  shape: .circle,
                ),
                child: Icon(icon, size: 26, color: YarnColors.danger),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: .center,
                style: const TextStyle(fontSize: 20, fontWeight: .w700),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: .center,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: YarnColors.muted,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                spacing: 10,
                children: [
                  button('Cancel', YarnColors.soft, YarnColors.ink, false),
                  button(action, YarnColors.danger, Colors.white, true),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
