import 'package:material_ui/material_ui.dart';

abstract final class YarnColors {
  static const mint = Color(0xFF86FCE0);
  static const page = Color(0xFFF3F7F6);
  static const accent = Color(0xFF14E8C0);
  static const onAccent = Color(0xFF0B6B59);
  static const ink = Color(0xFF15181A);
  static const muted = Color(0xFF8E9694);
  static const mention = Color(0xFF3FA35B);
  static const divider = Color(0xFFE6EAE9);
  static const tile = Color(0xFFF6F5F3);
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

/// The mint wash at the top of both screens, fading to [end].
LinearGradient mintGradient({required Color end, double stop = 1}) {
  return LinearGradient(
    begin: .topCenter,
    end: .bottomCenter,
    colors: [YarnColors.mint, end],
    stops: [0, stop],
  );
}
