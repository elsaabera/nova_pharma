import 'package:flutter/material.dart';

/// Modern unified color palette for PharmaPOS with Light and Night (Dark) mode support
class AppColors {
  AppColors._();

  /// Global state flag for Dark / Night mode
  static bool isDarkMode = false;

  // --- Fixed Light & Dark Mode Palettes ---
  static const Color lightPrimary = Color(0xFF0F172A); // BlueBlack
  static const Color lightPrimaryDark = Color(0xFF020617);
  static const Color lightPrimaryLight = Color(0xFF1E293B);
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);

  static const Color darkPrimary = Color(0xFF38BDF8); // Vibrant Sky Neon
  static const Color darkPrimaryDark = Color(0xFF0284C7);
  static const Color darkPrimaryLight = Color(0xFF1E293B);
  static const Color darkBackground = Color(
    0xFF090D16,
  ); // Deep midnight blueblack
  static const Color darkSurface = Color(0xFF111827); // Dark slate card
  static const Color darkBorder = Color(0xFF1E293B); // Slate border
  static const Color darkTextPrimary = Color(0xFFF8FAFC); // Clean slate white
  static const Color darkTextSecondary = Color(0xFF94A3B8); // Muted slate

  // --- Adaptive Dynamic Getters ---
  static Color get primaryBlue => isDarkMode ? darkPrimary : lightPrimary;
  static Color get primaryBlueDark =>
      isDarkMode ? darkPrimaryDark : lightPrimaryDark;
  static Color get primaryBlueLight =>
      isDarkMode ? const Color(0xFF1E293B) : const Color(0xFF1E293B);
  static Color get primaryBlueExtraLight =>
      isDarkMode ? const Color(0xFF0F172A) : const Color(0xFF334155);
  static Color get primaryBlueHover =>
      isDarkMode ? const Color(0xFF0284C7) : const Color(0xFF1E293B);

  // BlueBlack Named Aliases
  static Color get blueBlack =>
      isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF0F172A);
  static Color get blueBlackDark => const Color(0xFF020617);
  static Color get blueBlackLight => const Color(0xFF1E293B);
  static Color get blueBlackHover =>
      isDarkMode ? const Color(0xFF0284C7) : const Color(0xFF1E293B);

  // Secondary Colors
  static Color get secondaryBlue =>
      isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF1E293B);
  static const Color secondaryBlueDark = Color(0xFF0F172A);
  static const Color secondaryPurple = Color(0xFF6366F1);
  static const Color secondaryPurpleLight = Color(0xFF818CF8);
  static const Color secondaryPurpleDark = Color(0xFF3730A3);

  // Accent Colors
  static const Color accentGreen = Color(0xFF10B981);
  static const Color accentGreenLight = Color(0xFF34D399);
  static const Color accentOrange = Color(0xFFF97316);
  static const Color accentOrangeLight = Color(0xFFFB923C);
  static const Color accentRed = Color(0xFFEF4444);
  static const Color accentRedLight = Color(0xFFF87171);
  static const Color accentCyan = Color(0xFF06B6D4);
  static const Color accentPink = Color(0xFFEC4899);

  // Pure Constants for fixed elements
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color pureWhite54 = Color(0x8AFFFFFF); // White with 54% opacity
  static const Color pureBlack = Color(0xFF000000);

  // Adaptive Neutrals & Grays
  static Color get white => isDarkMode ? darkSurface : const Color(0xFFFFFFFF);
  static Color get black =>
      isDarkMode ? const Color(0xFFF8FAFC) : const Color(0xFF111827);
  static Color get textGray =>
      isDarkMode ? darkTextSecondary : const Color(0xFF6B7280);
  static Color get lightGray =>
      isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFF3F4F6);
  static Color get borderGray =>
      isDarkMode ? darkBorder : const Color(0xFFE5E7EB);
  static Color get backgroundGray =>
      isDarkMode ? darkBackground : const Color(0xFFF9FAFB);
  static Color get gray50 =>
      isDarkMode ? darkBackground : const Color(0xFFF8FAFC);
  static Color get gray100 =>
      isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);
  static Color get gray200 =>
      isDarkMode ? const Color(0xFF24324D) : const Color(0xFFE2E8F0);
  static Color get gray300 =>
      isDarkMode ? const Color(0xFF334155) : const Color(0xFFCBD5E1);
  static Color get gray400 =>
      isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8);
  static Color get gray500 =>
      isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
  static Color get gray600 =>
      isDarkMode ? const Color(0xFFCBD5E1) : const Color(0xFF475569);
  static Color get gray700 =>
      isDarkMode ? const Color(0xFFE2E8F0) : const Color(0xFF334155);
  static Color get gray800 =>
      isDarkMode ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B);
  static Color get gray900 =>
      isDarkMode ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);

  // Text Colors
  static Color get textPrimary =>
      isDarkMode ? darkTextPrimary : lightTextPrimary;
  static Color get textSecondary =>
      isDarkMode ? darkTextSecondary : lightTextSecondary;
  static Color get textMuted =>
      isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFD1FAE5);
  static Color get successBackground =>
      isDarkMode ? const Color(0xFF064E3B) : const Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFED7AA);
  static Color get warningBackground =>
      isDarkMode ? const Color(0xFF78350F) : const Color(0xFFFEF3C7);
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEE2E2);
  static Color get errorBackground =>
      isDarkMode ? const Color(0xFF7F1D1D) : const Color(0xFFFEE2E2);
  static Color get info =>
      isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF0F172A);
  static Color get infoLight =>
      isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
  static Color get infoBackground =>
      isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);

  // Adaptive UI Elements
  static Color get background => isDarkMode ? darkBackground : lightBackground;
  static Color get surface => isDarkMode ? darkSurface : lightSurface;
  static Color get surfaceSubtle =>
      isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);
  static Color get surfaceMuted =>
      isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);
  static Color get cardBackground => isDarkMode ? darkSurface : lightSurface;
  static Color get border => isDarkMode ? darkBorder : lightBorder;
  static Color get borderSubtle =>
      isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);
  static Color get borderFocus =>
      isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF0F172A);
  static const Color logout = Color(0xFFEF4444);
  static Color get logoutHover =>
      isDarkMode ? const Color(0xFF7F1D1D) : const Color(0xFFFEE2E2);
  static Color get overlay =>
      isDarkMode ? const Color(0x99000000) : const Color(0x660F172A);

  // Gradient Colors & Gradients
  static const Color gradientStart = Color(0xFFF8FAFC);
  static const Color gradientEnd = Color(0xFFF1F5F9);

  static Color get backgroundGradientEnd =>
      isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);

  static const Color primaryGradientEnd = Color(0xFF1E293B);

  static LinearGradient get backgroundGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: isDarkMode
        ? const [Color(0xFF090D16), Color(0xFF0F172A)]
        : const [Color(0xFFF8FAFC), Color(0xFFF1F5F9)],
  );

  static LinearGradient get primaryGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: isDarkMode
        ? const [Color(0xFF1E293B), Color(0xFF334155)]
        : const [Color(0xFF0F172A), Color(0xFF1E293B)],
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E293B), Color(0xFF334155)],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF059669), Color(0xFF10B981)],
  );

  static const LinearGradient warningGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEA580C), Color(0xFFF97316)],
  );

  // Multi-tier Modern Diffuse Shadows
  static List<BoxShadow> get cardShadow => isDarkMode
      ? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ]
      : [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.02),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ];

  static List<BoxShadow> get cardShadowHover => isDarkMode
      ? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.55),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ]
      : [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ];

  static List<BoxShadow> get subtleShadow => isDarkMode
      ? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ]
      : [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ];

  static const List<BoxShadow> floatingButtonShadow = [
    BoxShadow(color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 6)),
  ];

  static const Color lightPurple = Color(0xFFE9D7FE);
  static const Color darkPurple = Color(0xFF7E22CE);
}
