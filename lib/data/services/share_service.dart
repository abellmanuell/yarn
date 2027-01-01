import 'dart:ui';

import 'package:share_plus/share_plus.dart';

/// Wraps the platform share sheet.
class ShareService {
  const ShareService();

  /// [origin] is where the iPad share popover points.
  Future<void> shareText(String text, {required Rect origin}) async {
    await SharePlus.instance.share(
      ShareParams(text: text, sharePositionOrigin: origin),
    );
  }
}
