import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme => _buildTheme(isDark: true);
  static ThemeData get lightTheme => _buildTheme(isDark: false);

  static ThemeData _buildTheme({required bool isDark}) {
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final fg = isDark ? AppColors.darkForeground : AppColors.lightForeground;
    final fgMuted = isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted;

    final colorScheme = ColorScheme(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: AppColors.crimson,
      onPrimary: Colors.white,
      secondary: AppColors.accent,
      onSecondary: Colors.white,
      error: AppColors.destructive,
      onError: Colors.white,
      surface: surface,
      onSurface: fg,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bg,
      textTheme: GoogleFonts.interTextTheme(
        TextTheme(
          displayLarge: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: fg),
          displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: fg),
          displaySmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: fg),
          headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: fg),
          titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: fg),
          titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: fg),
          bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: fg),
          bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: fg),
          bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: fgMuted),
          labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: fg),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
        iconTheme: IconThemeData(color: fg),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.darkInset.withOpacity(0.8) : AppColors.lightInset,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? AppColors.darkBorderAccent : AppColors.lightBorderAccent,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? AppColors.darkBorderAccent : AppColors.lightBorderAccent,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.crimson, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.destructive),
        ),
        hintStyle: TextStyle(color: isDark ? AppColors.darkForegroundFaint : AppColors.lightForegroundFaint),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.crimson,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        selectedItemColor: AppColors.crimson,
        unselectedItemColor: fgMuted,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
