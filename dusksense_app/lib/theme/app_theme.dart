import 'package:flutter/material.dart';

class AppTheme {
  // DuckSense Brand Logo Palette
  static const Color duckYellow = Color(0xFFF59E0B);      // Primary duck beak & IoT antenna yellow
  static const Color duckYellowLight = Color(0xFFFBBF24); // Light gold highlight
  static const Color duckYellowDark = Color(0xFFD97706);  // Deep amber shadow
  static const Color duckBlack = Color(0xFF0F172A);       // Sleek dark typography

  // Supporting Functional Palette
  static const Color primaryTeal = Color(0xFF0D9488);     // Secondary IoT teal
  static const Color primaryEmerald = Color(0xFF10B981);  // Healthy status emerald
  static const Color accentAmber = Color(0xFFF59E0B);     // Alias for duckYellow
  static const Color dangerRose = Color(0xFFEF4444);      // Alert / hazard red
  static const Color infoSky = Color(0xFF0284C7);         // Node / network blue
  static const Color purpleInfaq = Color(0xFF8B5CF6);     // Infaq distribution purple

  // Dark Theme Colors
  static const Color darkBg = Color(0xFF0A0E17);          // Deep midnight carbon background
  static const Color darkCard = Color(0xFF131B2E);        // Elevated card navy
  static const Color darkCardBorder = Color(0xFF1E293B);  // Card border stroke
  static const Color darkTextPrimary = Color(0xFFF8FAFC); // Crisp white text
  static const Color darkTextSecondary = Color(0xFF94A3B8);// Muted slate
  static const Color darkTextMuted = Color(0xFF64748B);   // Dimmed captions

  // Light Theme Colors
  static const Color lightBg = Color(0xFFF8FAFC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightCardBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);

  // Status Indicators
  static const Color statusOptimal = Color(0xFF10B981);
  static const Color statusWarning = Color(0xFFF59E0B);
  static const Color statusHazard = Color(0xFFEF4444);

  // Brand Gradients
  static const LinearGradient brandGradient = LinearGradient(
    colors: [duckYellow, duckYellowLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient iotGradient = LinearGradient(
    colors: [duckYellow, primaryTeal],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBg,
      primaryColor: duckYellow,
      colorScheme: const ColorScheme.dark(
        primary: duckYellow,
        secondary: primaryTeal,
        tertiary: primaryEmerald,
        surface: darkCard,
        error: dangerRose,
        onPrimary: Colors.black,
        onSurface: darkTextPrimary,
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: darkCardBorder, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBg,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: darkTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: darkTextPrimary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: duckYellow,
          foregroundColor: Colors.black,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: duckYellow,
          side: const BorderSide(color: duckYellow, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
    );
  }
}
