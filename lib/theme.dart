import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class KR {
  static const leaf = Color(0xFF1E6B3A);
  static const leafDeep = Color(0xFF0F3D22);
  static const sprout = Color(0xFFDCEFD8);
  static const turmeric = Color(0xFFF2A900);
  static const soil = Color(0xFF7A4E2D);
  static const red = Color(0xFFC8402E);
}

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: KR.leaf,
    brightness: b,
    primary: dark ? const Color(0xFF7BCB8A) : KR.leaf,
    secondary: KR.turmeric,
    surface: dark ? const Color(0xFF111A14) : Colors.white,
  );
  final bodyFont = GoogleFonts.mukta().fontFamily;
  final headFont = GoogleFonts.baloo2().fontFamily;
  final base = ThemeData(brightness: b, fontFamily: bodyFont).textTheme;
  TextStyle? head(TextStyle? x, {double h = 1.1}) =>
      x?.copyWith(fontFamily: headFont, fontWeight: FontWeight.w700, height: h);
  final text = base.copyWith(
    headlineLarge: head(base.headlineLarge),
    headlineMedium: head(base.headlineMedium),
    headlineSmall: head(base.headlineSmall, h: 1.15),
    titleLarge: head(base.titleLarge, h: 1.2),
    bodyLarge: base.bodyLarge?.copyWith(fontSize: 17, height: 1.45),
    bodyMedium: base.bodyMedium?.copyWith(fontSize: 16, height: 1.45),
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: bodyFont,
    colorScheme: scheme,
    textTheme: text,
    scaffoldBackgroundColor: dark ? const Color(0xFF0B120D) : const Color(0xFFF4F7F2),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surface,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .6)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(56, 56),
        textStyle: GoogleFonts.mukta(fontSize: 18, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 52),
        textStyle: GoogleFonts.mukta(fontSize: 17, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    chipTheme: ChipThemeData(
      labelStyle: GoogleFonts.mukta(fontSize: 15, fontWeight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF17221A) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: scheme.outlineVariant)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: scheme.outlineVariant)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      labelTextStyle: WidgetStatePropertyAll(GoogleFonts.mukta(fontSize: 14, fontWeight: FontWeight.w600)),
    ),
  );
}
