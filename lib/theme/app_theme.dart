import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static const sans = 'Inter';
  static const mono = 'JetBrainsMono';

  // Texto monoespaciado para cifras, fechas, dominios y hashes.
  static TextStyle monoStyle({
    double size = 12,
    Color color = AppColors.textSecondary,
    FontWeight weight = FontWeight.w400,
  }) {
    return TextStyle(
      fontFamily: mono,
      fontSize: size,
      color: color,
      fontWeight: weight,
    );
  }

  static ThemeData dark() {
    final radius6 = BorderRadius.circular(6);
    const borderSide = BorderSide(color: AppColors.border);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: sans,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.teal,
        onPrimary: AppColors.background,
        secondary: AppColors.gold,
        onSecondary: AppColors.background,
        tertiary: AppColors.blue,
        error: AppColors.danger,
        surface: AppColors.surface,
        onSurface: AppColors.text,
        onSurfaceVariant: AppColors.textMuted,
        outline: AppColors.border,
        outlineVariant: AppColors.border,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontFamily: sans,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: borderSide,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        hintStyle: const TextStyle(color: AppColors.textMuted),
        helperStyle: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        errorStyle: const TextStyle(color: AppColors.danger, fontSize: 12),
        border: OutlineInputBorder(borderRadius: radius6, borderSide: borderSide),
        enabledBorder:
            OutlineInputBorder(borderRadius: radius6, borderSide: borderSide),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius6,
          borderSide: const BorderSide(color: AppColors.teal),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius6,
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius6,
          borderSide: const BorderSide(color: AppColors.danger),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.teal,
          foregroundColor: AppColors.background,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: radius6),
          textStyle: const TextStyle(
              fontFamily: sans, fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.gold,
          side: const BorderSide(color: AppColors.gold),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: radius6),
          textStyle: const TextStyle(
              fontFamily: sans, fontSize: 15, fontWeight: FontWeight.w500),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        side: borderSide,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        labelStyle:
            const TextStyle(fontSize: 13, color: AppColors.textSecondary),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.surfaceRaised,
        contentTextStyle: TextStyle(fontFamily: sans, color: AppColors.text),
        behavior: SnackBarBehavior.floating,
      ),
      popupMenuTheme: const PopupMenuThemeData(
        color: AppColors.surfaceRaised,
        textStyle: TextStyle(fontFamily: sans, color: AppColors.text),
      ),
      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: AppColors.teal),
      dividerColor: AppColors.border,
    );
  }
}
