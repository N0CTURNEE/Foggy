import 'package:flutter/material.dart';

                                                                     
class SX {
  SX._();
  static const bg = Color(0xFF080C11);
  static const surface = Color(0xFF111820);
  static const surface2 = Color(0xFF18212B);
  static const stroke = Color(0xFF243140);
  static const cyan = Color(0xFF22D3EE);
  static const mint = Color(0xFF34F5C5);
  static const violet = Color(0xFF8B7CFF);
  static const danger = Color(0xFFFF6B7A);
  static const text = Color(0xFFE7EEF5);
  static const muted = Color(0xFF8A99A8);

  static const encodeGradient = LinearGradient(colors: [cyan, Color(0xFF4F8CFF)]);
  static const decodeGradient = LinearGradient(colors: [mint, cyan]);
}

class AppTheme {
  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: SX.cyan,
      brightness: Brightness.dark,
    ).copyWith(
      primary: SX.cyan,
      secondary: SX.mint,
      surface: SX.surface,
      error: SX.danger,
    );
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: c, width: w),
        );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: SX.bg,
      canvasColor: SX.surface,
      textTheme: ThemeData.dark().textTheme.apply(
            bodyColor: SX.text,
            displayColor: SX.text,
          ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SX.bg.withValues(alpha: 0.55),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        labelStyle: const TextStyle(color: SX.muted),
        floatingLabelStyle: const TextStyle(color: SX.cyan),
        border: border(SX.stroke),
        enabledBorder: border(SX.stroke),
        focusedBorder: border(SX.cyan, 1.6),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: SX.surface2,
        contentTextStyle: const TextStyle(color: SX.text),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: SX.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: SX.surface,
        modalBackgroundColor: SX.surface,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
    );
  }
}
