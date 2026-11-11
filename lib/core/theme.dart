import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App theme defining a unique, flat architectural dark design system with
/// tactile touch interaction (no expanding ripples, zero shadows, clean lines).
class AppTheme {
  // Primary typography & accents
  static const Color alabaster = Color(0xFFF5F5F3);   // Warm alabaster for crisp primary text
  static const Color emerald = Color(0xFF059669);     // Mature deep emerald (non-glowing, neat)
  static const Color emeraldDark = Color(0xFF047857);
  static const Color emeraldSurface = Color(0xFF13221C); // Subtle matte dark green surface
  static const Color emeraldBorder = Color(0xFF1E4334);  // Precise border for emerald highlights

  // Matte background & surfaces (no shadows, flat architectural aesthetic)
  static const Color darkBg = Color(0xFF0F1013);
  static const Color surface = Color(0xFF16181D);
  static const Color surfaceElevated = Color(0xFF1E2027);
  static const Color border = Color(0xFF282B34);
  static const Color borderSubtle = Color(0xFF20222A);

  // Muted and subtle typography
  static const Color mutedText = Color(0xFF8E93A0);
  static const Color subtleText = Color(0xFF5D6270);
  static const Color errorRed = Color(0xFFE05252);
  static const Color errorSurface = Color(0xFF261616);
  static const Color warningOrange = Color(0xFFD97706);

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

  /// Distinctive Display styling for prominent headlines
  static TextStyle displayStyle({
    double fontSize = 22,
    FontWeight fontWeight = FontWeight.w700,
    Color color = alabaster,
    double? letterSpacing = -0.5,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  /// Clean grotesque body font
  static TextStyle bodyStyle({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = alabaster,
    double? height,
  }) {
    return GoogleFonts.dmSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  static ThemeData get darkTheme {
    final baseTextTheme = GoogleFonts.dmSansTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBg,
      primaryColor: emerald,
      shadowColor: Colors.transparent, // Zero shadows across the whole app
      splashFactory: NoSplash.splashFactory, // Replaces expanding water ripple with instant response
      splashColor: Colors.transparent,
      highlightColor: const Color(0x14FFFFFF), // Subtle instantaneous uniform press highlight
      colorScheme: const ColorScheme.dark(
        primary: emerald,
        secondary: emeraldDark,
        surface: surface,
        error: errorRed,
        onPrimary: alabaster,
        onSurface: alabaster,
        shadow: Colors.transparent,
      ),
      textTheme: baseTextTheme.copyWith(
        headlineLarge: GoogleFonts.spaceGrotesk(
          color: alabaster,
          fontSize: 26,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
        ),
        headlineMedium: GoogleFonts.spaceGrotesk(
          color: alabaster,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleLarge: GoogleFonts.spaceGrotesk(
          color: alabaster,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        titleMedium: GoogleFonts.spaceGrotesk(
          color: alabaster,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: GoogleFonts.dmSans(
          color: alabaster,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
        bodyMedium: GoogleFonts.dmSans(
          color: mutedText,
          fontSize: 13,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
        labelLarge: GoogleFonts.dmSans(
          color: alabaster,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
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
        titleTextStyle: GoogleFonts.spaceGrotesk(
          color: alabaster,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        iconTheme: const IconThemeData(color: alabaster),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: alabaster,
        unselectedLabelColor: mutedText,
        indicatorColor: emerald,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: border,
        labelStyle: GoogleFonts.spaceGrotesk(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.spaceGrotesk(
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceElevated,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        hintStyle: GoogleFonts.dmSans(color: subtleText, fontSize: 13),
        labelStyle: GoogleFonts.dmSans(color: mutedText, fontSize: 13),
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
          textStyle: GoogleFonts.spaceGrotesk(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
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
          textStyle: GoogleFonts.spaceGrotesk(
            fontSize: 13,
            fontWeight: FontWeight.w500,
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
