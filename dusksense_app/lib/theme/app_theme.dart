import 'package:flutter/material.dart';

class AppTheme {
  // DuskSense Farm Palette
  static const Color duckYellow = Color(0xFFFFB300);      // Vibrant duck beak & sunny egg yolk yellow
  static const Color duckYellowLight = Color(0xFFFFCA28); // Sunny feather highlight
  static const Color duckYellowDark = Color(0xFFF57F17);  // Deep golden honey
  static const Color duckBlack = Color(0xFF0F172A);       // Sleek typography

  // Supporting Pond & Farm Palette
  static const Color primaryTeal = Color(0xFF0D9488);     // Clean pond teal
  static const Color primaryEmerald = Color(0xFF10B981);  // Healthy pasture emerald
  static const Color accentAmber = Color(0xFFFF9800);     // Warm egg yolk amber
  static const Color dangerRose = Color(0xFFEF4444);      // Alert / hazard crimson
  static const Color infoSky = Color(0xFF0284C7);         // Air & humidity sky blue
  static const Color purpleInfaq = Color(0xFF8B5CF6);     // Charity infaq distribution purple
  static const Color warmEgg = Color(0xFFFFFBEB);        // Warm eggshell cream

  // Warm Duck Farm Dark Theme Colors
  static const Color darkBg = Color(0xFF0D121D);          // Warm midnight charcoal
  static const Color darkCard = Color(0xFF161E2E);        // Warm elevated coop card
  static const Color darkCardBorder = Color(0xFF26334D);  // Warm border stroke
  static const Color darkTextPrimary = Color(0xFFF8FAFC); // Crisp white text
  static const Color darkTextSecondary = Color(0xFFCBD5E1);// Soft slate text
  static const Color darkTextMuted = Color(0xFF94A3B8);   // Muted captions

  // Status Indicators
  static const Color statusOptimal = Color(0xFF10B981);
  static const Color statusWarning = Color(0xFFFFB300);
  static const Color statusHazard = Color(0xFFEF4444);

  // Brand Gradients
  static const LinearGradient brandGradient = LinearGradient(
    colors: [duckYellow, duckYellowLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient duckCardGradient = LinearGradient(
    colors: [Color(0xFF1A2336), Color(0xFF121826)],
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
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: darkCardBorder, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBg,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: darkTextPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: darkTextPrimary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: duckYellow,
          foregroundColor: Colors.black,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: duckYellow,
          side: const BorderSide(color: duckYellow, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ),
    );
  }
}
