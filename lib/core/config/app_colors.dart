import 'dart:ui';

class AppColors {
  AppColors._();

  // Primary
  static const crimson = Color(0xFFDC143C);
  static const accent = Color(0xFFFF3333);

  // Red palette
  static const red950 = Color(0xFF330000);
  static const red900 = Color(0xFF660000);
  static const red800 = Color(0xFF8B0000);
  static const red700 = Color(0xFFB22222);
  static const red600 = Color(0xFFDC143C);
  static const red500 = Color(0xFFFF0000);
  static const red400 = Color(0xFFFF3333);
  static const red300 = Color(0xFFFF6B6B);
  static const red200 = Color(0xFFFFB3B3);
  static const red100 = Color(0xFFFFCCCC);

  // Supplementary
  static const green = Color(0xFF10B981);
  static const blue = Color(0xFF3B82F6);
  static const destructive = Color(0xFFEF4444);

  // Dark mode
  static const darkBackground = Color(0xFF1F1F1F);
  static const darkSurface = Color(0xFF2A2A2A);
  static const darkInset = Color(0xFF0F0F0F);
  static const darkElevated = Color(0xFF3A3A3A);
  static const darkForeground = Color(0xFFFFFFFF);
  static final darkForegroundSecondary = const Color(0xFFFFFFFF).withOpacity(0.8);
  static final darkForegroundMuted = const Color(0xFFFFFFFF).withOpacity(0.6);
  static final darkForegroundFaint = const Color(0xFFFFFFFF).withOpacity(0.4);
  static final darkBorderDefault = const Color(0xFFFFFFFF).withOpacity(0.06);
  static final darkBorderAccent = const Color(0xFFDC143C).withOpacity(0.3);

  // Light mode
  static const lightBackground = Color(0xFFF8F9FA);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightInset = Color(0xFFF1F3F5);
  static const lightElevated = Color(0xFFE9ECEF);
  static const lightForeground = Color(0xFF1A1A2E);
  static const lightForegroundSecondary = Color(0xFF343A40);
  static const lightForegroundMuted = Color(0xFF6C757D);
  static const lightForegroundFaint = Color(0xFFADB5BD);
  static final lightBorderDefault = const Color(0xFF000000).withOpacity(0.08);
  static final lightBorderAccent = const Color(0xFFDC143C).withOpacity(0.25);

  // Severity colors
  static const severityLow = red950;
  static const severityMedium = red700;
  static const severityHigh = red400;
  static const severityCritical = crimson;

  // Priority colors
  static const priorityPrimary = red500;
  static const prioritySecondary = red200;
  static const priorityTertiary = Color(0xFFFFFFFF);
}
