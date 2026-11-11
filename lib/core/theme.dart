import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App theme defining the minimal, modern dark design system for S-Tracker.
/// Features warm alabaster (#FBFBF9), emerald green (#059669) for emphasis,
/// zero shadows, clean borders, and uniform touch feedback (no expanding ripples).
class AppTheme {
  // Brand colors specified by user requirements
  static const Color alabaster = Color(0xFFFBFBF9); // Primary warm typography & headers
  static const Color emerald = Color(0xFF059669);   // Primary emphasis (progress, urgency)
  static const Color emeraldLight = Color(0xFF10B981);
  static const Color emeraldDark = Color(0xFF047857);
  static const Color emeraldSurface = Color(0xFF0E231B); // Subtle matte dark emerald backing
  static const Color emeraldBorder = Color(0xFF165239);  // Clean border for emerald highlights

  // Dark backgrounds & surfaces (clean, neat, zero shadows)
  static const Color darkBg = Color(0xFF0D0F14);
  static const Color surface = Color(0xFF151821);
  static const Color surfaceElevated = Color(0xFF1D2230);
  static const Color border = Color(0xFF262C3D);
  static const Color borderSubtle = Color(0xFF1C212E);

  // Muted and subtle typography
  static const Color mutedText = Color(0xFF8E96A8);
  static const Color subtleText = Color(0xFF575F73);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color errorSurface = Color(0xFF251518);
  static const Color warningOrange = Color(0xFFF59E0B);

  /// Distinctive Monospace styling for course codes, dates, percentages, and chapter indices
  static TextStyle monoStyle({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w600,
    Color color = alabaster,
    double? letterSpacing,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  /// Display typography for headings & titles using Plus Jakarta Sans
  static TextStyle displayStyle({
    double fontSize = 22,
    FontWeight fontWeight = FontWeight.w700,
    Color color = alabaster,
    double? letterSpacing = -0.3,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  /// Clean body font using Plus Jakarta Sans
  static TextStyle bodyStyle({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = alabaster,
    double? height,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBg,
      primaryColor: emerald,
      shadowColor: Colors.transparent,

      // Unique touch feedback: disables the expanding water-ripple animation
      // from the contact point, replacing it with a clean uniform surface highlight.
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: const Color(0x1A059669), // Uniform 10% emerald sheen on press

      colorScheme: const ColorScheme.dark(
        primary: emerald,
        secondary: emeraldDark,
        surface: surface,
        error: errorRed,
        onPrimary: alabaster,
        onSurface: alabaster,
        shadow: Colors.transparent,
      ),

      textTheme: TextTheme(
        headlineLarge: GoogleFonts.plusJakartaSans(
          color: alabaster,
          fontSize: 26,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        headlineMedium: GoogleFonts.plusJakartaSans(
          color: alabaster,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleLarge: GoogleFonts.plusJakartaSans(
          color: alabaster,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleMedium: GoogleFonts.plusJakartaSans(
          color: alabaster,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: GoogleFonts.plusJakartaSans(
          color: alabaster,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          color: mutedText,
          fontSize: 13,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
        labelLarge: GoogleFonts.plusJakartaSans(
          color: alabaster,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        labelSmall: GoogleFonts.jetBrainsMono(
          color: subtleText,
          fontSize: 10,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.3,
        ),
      ),

      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: border, width: 1),
        ),
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: darkBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          color: alabaster,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        iconTheme: const IconThemeData(color: alabaster),
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: alabaster,
        unselectedLabelColor: mutedText,
        indicatorColor: emerald,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: border,
        splashFactory: NoSplash.splashFactory,
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceElevated,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        hintStyle: GoogleFonts.plusJakartaSans(color: subtleText, fontSize: 13),
        labelStyle: GoogleFonts.plusJakartaSans(color: mutedText, fontSize: 13),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: emerald, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: errorRed),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: emerald,
          foregroundColor: alabaster,
          elevation: 0,
          shadowColor: Colors.transparent,
          splashFactory: NoSplash.splashFactory,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: alabaster,
          elevation: 0,
          shadowColor: Colors.transparent,
          splashFactory: NoSplash.splashFactory,
          side: const BorderSide(color: border),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          splashFactory: NoSplash.splashFactory,
          foregroundColor: alabaster,
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          splashFactory: NoSplash.splashFactory,
          highlightColor: const Color(0x14FFFFFF),
        ),
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: emerald,
        foregroundColor: alabaster,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        disabledElevation: 0,
        splashColor: Colors.transparent,
        shape: CircleBorder(),
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          side: BorderSide(color: border, width: 1),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: border),
        ),
      ),
    );
  }
}
