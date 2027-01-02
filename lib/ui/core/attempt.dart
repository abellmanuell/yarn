import 'package:flutter/services.dart';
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
    _say(messenger, error.message);
    return false;
  }
}

/// Like [attempt], for choosing something from the photo library.
Future<void> attemptPick(
  BuildContext context,
  Future<void> Function() pick,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await pick();
  } on PlatformException {
    // Such as a photo that is only in iCloud and can't be downloaded.
    _say(messenger, "Couldn't open that. Try another one.");
  }
}

void _say(ScaffoldMessengerState messenger, String message) {
  if (!messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), behavior: .floating));
}
