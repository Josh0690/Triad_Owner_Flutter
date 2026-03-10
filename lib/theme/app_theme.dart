import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppThemeMode { light, dark, espresso, sage, blush }

class AppColors {
  final Color bg;
  final Color card;
  final Color text;
  final Color text2;
  final Color muted;
  final Color primary;
  final Color primaryLight;
  final Color primaryMed;
  final Color green;
  final Color greenLight;
  final Color amber;
  final Color amberLight;
  final Color red;
  final Color redLight;
  final Color blue;
  final Color blueLight;
  final Color line;

  const AppColors({
    required this.bg,
    required this.card,
    required this.text,
    required this.text2,
    required this.muted,
    required this.primary,
    required this.primaryLight,
    required this.primaryMed,
    required this.green,
    required this.greenLight,
    required this.amber,
    required this.amberLight,
    required this.red,
    required this.redLight,
    required this.blue,
    required this.blueLight,
    required this.line,
  });
}

class AppTheme {
  static const light = AppColors(
    bg: Color(0xFFF4F2EE),
    card: Color(0xFFFFFFFF),
    text: Color(0xFF1A1410),
    text2: Color(0xFF3A3028),
    muted: Color(0xFF8A8278),
    primary: Color(0xFFC8501A),
    primaryLight: Color(0x1FC8501A),
    primaryMed: Color(0x3FC8501A),
    green: Color(0xFF1A9E5C),
    greenLight: Color(0x1F1A9E5C),
    amber: Color(0xFFE07B10),
    amberLight: Color(0x21E07B10),
    red: Color(0xFFD03030),
    redLight: Color(0x1FD03030),
    blue: Color(0xFF2563EB),
    blueLight: Color(0x192563EB),
    line: Color(0xFFE8E4DE),
  );

  static const dark = AppColors(
    bg: Color(0xFF1A1410),
    card: Color(0xFF221E19),
    text: Color(0xFFF0EBE4),
    text2: Color(0xFFC8C0B8),
    muted: Color(0xFF7A7068),
    primary: Color(0xFFE0622A),
    primaryLight: Color(0x23E0622A),
    primaryMed: Color(0x47E0622A),
    green: Color(0xFF22C770),
    greenLight: Color(0x1F22C770),
    amber: Color(0xFFF59E0B),
    amberLight: Color(0x21F59E0B),
    red: Color(0xFFEF4444),
    redLight: Color(0x21EF4444),
    blue: Color(0xFF60A5FA),
    blueLight: Color(0x1F60A5FA),
    line: Color(0xFF2E2820),
  );

  static const espresso = AppColors(
    bg: Color(0xFF1C1209),
    card: Color(0xFF251A0E),
    text: Color(0xFFF5EFE8),
    text2: Color(0xFFD4C4B0),
    muted: Color(0xFF6E5E50),
    primary: Color(0xFFD4622A),
    primaryLight: Color(0x23D4622A),
    primaryMed: Color(0x47D4622A),
    green: Color(0xFF27AE60),
    greenLight: Color(0x1F27AE60),
    amber: Color(0xFFE8A020),
    amberLight: Color(0x21E8A020),
    red: Color(0xFFE03030),
    redLight: Color(0x21E03030),
    blue: Color(0xFF4E8BDC),
    blueLight: Color(0x1F4E8BDC),
    line: Color(0xFF332518),
  );

  static const sage = AppColors(
    bg: Color(0xFFEEF3E8),
    card: Color(0xFFF5FAF1),
    text: Color(0xFF182010),
    text2: Color(0xFF2E4020),
    muted: Color(0xFF607050),
    primary: Color(0xFF4A7C3F),
    primaryLight: Color(0x1F4A7C3F),
    primaryMed: Color(0x3F4A7C3F),
    green: Color(0xFF2E7D32),
    greenLight: Color(0x1F2E7D32),
    amber: Color(0xFFA07820),
    amberLight: Color(0x1FA07820),
    red: Color(0xFFC0392B),
    redLight: Color(0x1FC0392B),
    blue: Color(0xFF2563EB),
    blueLight: Color(0x192563EB),
    line: Color(0xFFDCE8D4),
  );

  static const blush = AppColors(
    bg: Color(0xFFFDF6F0),
    card: Color(0xFFFFF9F5),
    text: Color(0xFF2C1810),
    text2: Color(0xFF4A2E20),
    muted: Color(0xFF9A7060),
    primary: Color(0xFFC0392B),
    primaryLight: Color(0x1CC0392B),
    primaryMed: Color(0x3DC0392B),
    green: Color(0xFF1A9E5C),
    greenLight: Color(0x1C1A9E5C),
    amber: Color(0xFFE07B10),
    amberLight: Color(0x1FE07B10),
    red: Color(0xFFC0392B),
    redLight: Color(0x1FC0392B),
    blue: Color(0xFF2563EB),
    blueLight: Color(0x192563EB),
    line: Color(0xFFF0E0D8),
  );

  static AppColors of(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light: return light;
      case AppThemeMode.dark: return dark;
      case AppThemeMode.espresso: return espresso;
      case AppThemeMode.sage: return sage;
      case AppThemeMode.blush: return blush;
    }
  }

  static ThemeData materialTheme(AppThemeMode mode) {
    final c = of(mode);
    final isDark = mode == AppThemeMode.dark || mode == AppThemeMode.espresso;
    return ThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: c.bg,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: c.primary,
        onPrimary: Colors.white,
        secondary: c.green,
        onSecondary: Colors.white,
        error: c.red,
        onError: Colors.white,
        surface: c.card,
        onSurface: c.text,
      ),
      textTheme: GoogleFonts.dmSansTextTheme().apply(
        bodyColor: c.text,
        displayColor: c.text,
      ),
      cardTheme: CardThemeData(
        color: c.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
          side: BorderSide(color: c.line),
        ),
      ),
      dividerColor: c.line,
      useMaterial3: true,
    );
  }
}

TextStyle playfair({double size = 16, FontWeight weight = FontWeight.w900, Color? color}) {
  return GoogleFonts.playfairDisplay(fontSize: size, fontWeight: weight, color: color);
}

TextStyle dmSans({double size = 14, FontWeight weight = FontWeight.w400, Color? color}) {
  return GoogleFonts.dmSans(fontSize: size, fontWeight: weight, color: color);
}
