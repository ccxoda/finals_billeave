import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const primary = Color(0xFF1B6A6B);
  static const primaryLight = Color(0xFF3AA79B);
  static const background = Color(0xFFF2F5E1);
  static const surface = Colors.white;
  static const textDark = Color(0xFF1E1E2D);
  static const paid = Color(0xFF157879);
  static const upcoming = Color(0xFFE8AD09);
  static const overdue = Color(0xFFD42E2E);
}

class AppTheme {
  static ThemeData get light {
    final baseTextTheme = GoogleFonts.momoTrustSansTextTheme();
    final displayFont = GoogleFonts.momoTrustDisplay();

    return ThemeData(
      textTheme: baseTextTheme.copyWith(
        displayLarge: displayFont.copyWith(fontSize: 57),
        displayMedium: displayFont.copyWith(fontSize: 45),
        displaySmall: displayFont.copyWith(fontSize: 36),
        headlineLarge: displayFont.copyWith(fontSize: 32),
        headlineMedium: displayFont.copyWith(fontSize: 28),
        headlineSmall: displayFont.copyWith(fontSize: 24),
        titleLarge: displayFont.copyWith(fontSize: 22),
      ),
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        surface: AppColors.surface,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: _border(Colors.grey.shade400),
        enabledBorder: _border(Colors.grey.shade400),
        focusedBorder: _border(AppColors.primary),
      ),
    );
  }

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(24),
    borderSide: BorderSide(color: color),
  );
}
