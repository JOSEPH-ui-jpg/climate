import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// RiceAdvisor PH design tokens.
class AppTheme {
  AppTheme._();

  static const String fontFamily = 'Poppins';

  static const Color forest = Color(0xFF1B4332);
  static const Color leaf = Color(0xFF40916C);
  static const Color mint = Color(0xFF74C69D);
  static const Color sky = Color(0xFF90E0EF);
  static const Color gold = Color(0xFFFFB703);
  static const Color amber = Color(0xFFFB8500);
  static const Color soil = Color(0xFF6B4226);
  static const Color cream = Color(0xFFF5F3ED);
  static const Color charcoal = Color(0xFF1A1A2E);
  static const Color navy = Color(0xFF1A1A2E);
  static const Color mist = cream;
  static const Color sectionLabel = Color(0xFF6B7B72);

  static TextStyle poppins({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle displaySerif({
    double fontSize = 28,
    Color color = Colors.white,
    FontWeight fontWeight = FontWeight.w700,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: 1.1,
    );
  }

  static BoxDecoration cardDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.05),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );

  static ThemeData get theme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: leaf,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: cream,
    );

    return base.copyWith(
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: forest,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 4,
        overlayShape: SliderComponentShape.noOverlay,
      ),
    );
  }
}
