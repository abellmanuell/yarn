import 'package:flutter/services.dart';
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

  /// For deleting, and for what went wrong.
  static const danger = Color(0xFFD5303E);
  static const dangerTint = Color(0xFFFDECEE);
}

/// Widest the phone layout grows on tablets and in landscape.
const double maxContentWidth = 560;

/// Side margin shared by every screen.
const double pageMargin = 16;

/// How long small changes take to animate.
const quick = Duration(milliseconds: 220);

ThemeData yarnTheme() {
  const button = TextStyle(
    fontFamily: 'Figtree',
    fontSize: 15.5,
    fontWeight: .w600,
  );
  return ThemeData(
    fontFamily: 'Figtree',
    colorScheme: .fromSeed(
      seedColor: YarnColors.accent,
      primary: YarnColors.accent,
      onPrimary: YarnColors.onAccent,
      surface: Colors.white,
      onSurface: YarnColors.ink,
      error: YarnColors.danger,
    ),
    scaffoldBackgroundColor: YarnColors.page,
    dividerColor: YarnColors.divider,
    appBarTheme: const AppBarTheme(
      backgroundColor: YarnColors.page,
      foregroundColor: YarnColors.ink,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: TextStyle(
        fontFamily: 'Figtree',
        fontSize: 17.5,
        fontWeight: .w600,
        color: YarnColors.ink,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: .circular(28)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: YarnColors.divider,
      shape: RoundedRectangleBorder(
        borderRadius: .vertical(top: .circular(28)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: .floating,
      backgroundColor: YarnColors.ink,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: .circular(16)),
      contentTextStyle: const TextStyle(
        fontFamily: 'Figtree',
        fontSize: 15,
        color: Colors.white,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(textStyle: button),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: const StadiumBorder(),
        textStyle: button,
        disabledBackgroundColor: YarnColors.soft,
        disabledForegroundColor: YarnColors.muted,
      ),
    ),
  );
}
