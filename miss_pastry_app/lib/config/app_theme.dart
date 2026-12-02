import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Token warna dan tema visual Miss Pastry sesuai prototipe Figma.
class AppColors {
  static const Color primary = Color(0xFFC76B54);
  static const Color secondary = Color(0xFFD49A89);
  static const Color accent = Color(0xFFF2C6C2);
  static const Color background = Color(0xFFFDF5F5);
  static const Color surface = Colors.white;
  static const Color textDark = Color(0xFF2C1A16);
  static const Color textBrown = Color(0xFF8B5A50);
  static const Color softGreen = Color(0xFFE3F2E1);
  static const Color softRed = Color(0xFFFDE2E2);
  static const Color softAmber = Color(0xFFFFF4E5);
}

class AppTheme {
  static ThemeData buildTheme(BuildContext context) {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
        bodyColor: AppColors.textDark,
        displayColor: AppColors.textDark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: AppColors.textDark),
      ),
    );
  }
}
