import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:warsha_app/core/theme/app_colors.dart';

class AppTheme {
  static ThemeData light({String locale = 'ar'}) => _build(
        locale: locale,
        colors: AppColorTokens.light,
        brightness: Brightness.light,
      );

  static ThemeData dark({String locale = 'ar'}) => _build(
        locale: locale,
        colors: AppColorTokens.dark,
        brightness: Brightness.dark,
      );

  static ThemeData _build({
    required String locale,
    required AppColorTokens colors,
    required Brightness brightness,
  }) {
    final isDark = brightness == Brightness.dark;
    final baseTextTheme = locale == 'ar'
        ? GoogleFonts.cairoTextTheme(isDark ? ThemeData.dark().textTheme : null)
        : GoogleFonts.interTextTheme(isDark ? ThemeData.dark().textTheme : null);
    // A real type scale: display/headline/title/body/label roles get
    // distinct sizes and weights so feature code has somewhere deliberate
    // to reach for instead of every heading defaulting to the same bold
    // ad-hoc inline TextStyle. `.copyWith` on the existing per-role style
    // (rather than a bare TextStyle) keeps the Cairo/Inter font family.
    final textTheme = baseTextTheme.copyWith(
      displaySmall: baseTextTheme.displaySmall?.copyWith(fontSize: 28, fontWeight: FontWeight.w700),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(fontSize: 22, fontWeight: FontWeight.w700),
      titleLarge: baseTextTheme.titleLarge?.copyWith(fontSize: 18, fontWeight: FontWeight.w600),
      titleMedium: baseTextTheme.titleMedium?.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(fontSize: 15, fontWeight: FontWeight.w400),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(fontSize: 14, fontWeight: FontWeight.w400),
      labelLarge: baseTextTheme.labelLarge?.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
      labelSmall: baseTextTheme.labelSmall?.copyWith(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.2),
    );
    final colorScheme = ColorScheme.fromSeed(
      seedColor: colors.primary,
      brightness: brightness,
      primary: colors.primary,
      secondary: colors.secondary,
      surface: colors.surface,
      error: colors.error,
      onPrimary: Colors.white,
      onSurface: colors.textPrimary,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      extensions: [colors],
      scaffoldBackgroundColor: colors.background,
      textTheme: textTheme.apply(
        bodyColor: colors.textPrimary,
        displayColor: colors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: colors.card,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.card,
        labelStyle: TextStyle(color: colors.textSecondary),
        hintStyle: TextStyle(color: colors.textTertiary),
        border: _inputBorder(colors.border),
        enabledBorder: _inputBorder(colors.border),
        focusedBorder: _inputBorder(colors.primary, width: 2),
        errorBorder: _inputBorder(colors.error),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          side: BorderSide(color: colors.primary),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: colors.primary),
      ),
      listTileTheme: ListTileThemeData(
        tileColor: colors.card,
        textColor: colors.textPrimary,
        iconColor: colors.textSecondary,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        selectedItemColor: colors.primary,
        unselectedItemColor: colors.textSecondary,
        type: BottomNavigationBarType.fixed,
        backgroundColor: colors.card,
        elevation: 0,
      ),
      dividerTheme: DividerThemeData(color: colors.divider),
      iconTheme: IconThemeData(color: colors.textPrimary),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.card,
        contentTextStyle: TextStyle(color: colors.textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: colors.card,
          labelStyle: TextStyle(color: colors.textSecondary),
          border: _inputBorder(colors.border),
          enabledBorder: _inputBorder(colors.border),
          focusedBorder: _inputBorder(colors.primary, width: 2),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(colors.card),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
}
