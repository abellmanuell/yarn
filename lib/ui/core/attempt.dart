import 'package:material_ui/material_ui.dart';
import 'package:yarn/domain/app_exception.dart';

/// Runs something the user asked for. If it fails, says why at the bottom of
/// the screen. Returns whether it worked.
Future<bool> attempt(
  BuildContext context,
  Future<void> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    return true;
  } on AppException catch (error) {
    if (messenger.mounted) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(error.message), behavior: .floating),
        );
    }
    return false;
  }
}
