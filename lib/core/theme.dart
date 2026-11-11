import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App theme defining a high-tech developer terminal & cyber telemetry aesthetic.
/// Features technical dark carbon backgrounds, phosphor cyber-emerald (#00E599 / #059669),
/// monospace telemetry readouts, zero shadows, and precision hairline borders.
class AppTheme {
  // Brand colors & high-tech accents
  static const Color alabaster = Color(0xFFF2F5F8);   // Crisp cyber alabaster
  static const Color emerald = Color(0xFF00E599);     // High-tech phosphor emerald
  static const Color emeraldDark = Color(0xFF059669);
  static const Color emeraldSurface = Color(0xFF091C16); // Deep cyber emerald cell
  static const Color emeraldBorder = Color(0xFF0E4631);  // Precision technical emerald border

  // High-tech carbon & obsidian panels
  static const Color darkBg = Color(0xFF07090D);
  static const Color surface = Color(0xFF0D111A);
  static const Color surfaceElevated = Color(0xFF131924);
  static const Color border = Color(0xFF1C2536);
  static const Color borderSubtle = Color(0xFF141A26);

  // Telemetry metadata colors
  static const Color mutedText = Color(0xFF828F9F);
  static const Color subtleText = Color(0xFF4C586A);
  static const Color errorRed = Color(0xFFFF4848);
  static const Color errorSurface = Color(0xFF261214);
  static const Color warningOrange = Color(0xFFFFB020);

  /// Primary high-tech monospace typography (JetBrains Mono)
  static TextStyle monoStyle({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w600,
    Color color = alabaster,
    double? letterSpacing,
    double? height,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  /// High-tech geometric display font (Space Grotesk)
  static TextStyle displayStyle({
    double fontSize = 20,
    FontWeight fontWeight = FontWeight.w700,
    Color color = alabaster,
    double? letterSpacing = -0.3,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  /// Body font
  static TextStyle bodyStyle({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w400,
    Color color = alabaster,
    double? height,
  }) {
    return GoogleFonts.spaceGrotesk(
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

      // High-tech instant click feedback (no water ripples)
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: const Color(0x1400E599),

      colorScheme: const ColorScheme.dark(
        primary: emerald,
        secondary: emeraldDark,
        surface: surface,
        error: errorRed,
        onPrimary: darkBg,
        onSurface: alabaster,
        shadow: Colors.transparent,
      ),

      textTheme: TextTheme(
        headlineLarge: GoogleFonts.spaceGrotesk(
          color: alabaster,
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        headlineMedium: GoogleFonts.spaceGrotesk(
          color: alabaster,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleLarge: GoogleFonts.spaceGrotesk(
          color: alabaster,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: GoogleFonts.spaceGrotesk(
          color: alabaster,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: GoogleFonts.spaceGrotesk(
          color: alabaster,
          fontSize: 13,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
        bodyMedium: GoogleFonts.spaceGrotesk(
          color: mutedText,
          fontSize: 12,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
        labelLarge: GoogleFonts.jetBrainsMono(
          color: alabaster,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
        labelSmall: GoogleFonts.jetBrainsMono(
          color: subtleText,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),

      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: border, width: 1),
        ),
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: darkBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: GoogleFonts.jetBrainsMono(
          color: alabaster,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        iconTheme: const IconThemeData(color: alabaster),
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: emerald,
        unselectedLabelColor: mutedText,
        indicatorColor: emerald,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: border,
        splashFactory: NoSplash.splashFactory,
        labelStyle: GoogleFonts.jetBrainsMono(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
        unselectedLabelStyle: GoogleFonts.jetBrainsMono(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceElevated,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        hintStyle: GoogleFonts.jetBrainsMono(color: subtleText, fontSize: 12),
        labelStyle: GoogleFonts.jetBrainsMono(color: mutedText, fontSize: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: emerald, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: errorRed),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: emerald,
          foregroundColor: darkBg,
          elevation: 0,
          shadowColor: Colors.transparent,
          splashFactory: NoSplash.splashFactory,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
          textStyle: GoogleFonts.jetBrainsMono(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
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
            borderRadius: BorderRadius.circular(6),
          ),
          textStyle: GoogleFonts.jetBrainsMono(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          splashFactory: NoSplash.splashFactory,
          foregroundColor: emerald,
          textStyle: GoogleFonts.jetBrainsMono(
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          splashFactory: NoSplash.splashFactory,
          highlightColor: const Color(0x1400E599),
        ),
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: emerald,
        foregroundColor: darkBg,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        disabledElevation: 0,
        splashColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
          side: BorderSide(color: border, width: 1),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: border),
        ),
      ),
    );
  }
}
