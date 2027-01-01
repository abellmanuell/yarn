import 'package:material_ui/material_ui.dart';

/// Greens are the Foodrive brand colours (myfoodrive.com).
abstract final class YarnColors {
  static const brandTint = Color(0xFFD3F5E2);
  static const page = Colors.white;

  /// Fill for buttons, tiles and fields that sit directly on white.
  static const soft = Color(0xFFF3F5F4);
  static const accent = Color(0xFF028F54);
  static const onAccent = Colors.white;
  static const ink = Color(0xFF15181A);
  static const muted = Color(0xFF8E9694);
  static const mention = Color(0xFF007040);
  static const divider = Color(0xFFE8EBEA);
}

/// Widest the phone layout grows on tablets and in landscape.
const double maxContentWidth = 560;

/// Side margin shared by both screens.
const double pageMargin = 16;

ThemeData yarnTheme() {
  return ThemeData(
    fontFamily: 'Figtree',
    colorScheme: .fromSeed(
      seedColor: YarnColors.accent,
      primary: YarnColors.accent,
      onPrimary: YarnColors.onAccent,
      surface: Colors.white,
      onSurface: YarnColors.ink,
    ),
    scaffoldBackgroundColor: YarnColors.page,
  );
}
