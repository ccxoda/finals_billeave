import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const primary = Color(0xFF157879);
  static const background = Color(0xFFF2F5E1);
  static const surface = Colors.white;
  static const textDark = Color(0xFF1E1E2D);
  static const paid = Color(0xFF157879);
  static const upcoming = Color(0xFFE8AD09);
  static const overdue = Color(0xFFD42E2E);
}

class AppTheme {
  static ThemeData get light => ThemeData(
        textTheme: GoogleFonts.momoTrustSansTextTheme(),
        // fontFamily: 'MomoTrustSans',
        // textTheme: ThemeData.light().textTheme.apply(
        //   fontFamily: 'MomoTrustSans',
        // ),
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          surface: AppColors.surface,
        ),
        cardTheme: CardThemeData(
          color: AppColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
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
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      );
}