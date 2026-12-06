import 'package:flutter/material.dart';

/// Sega 25 design system — an Upper Egyptian (Sa'idi) craft palette.
///
/// The visual language borrows from things that actually belong to the Sa'id:
/// Nile indigo at dusk, mud-brick terracotta, kilim crimson, brass/gold,
/// palm green, and the warm parchment of old game boards.
class SegaTokens {
  SegaTokens._();

  // Base / surfaces ────────────────────────────────────────────────────────
  static const Color base = Color(0xFF0D0A13); // deep Nile night
  static const Color surface = Color(0xFF18121F); // warm dark plaster
  static const Color surfaceAlt = Color(0xFF241A2C); // lifted clay
  static const Color scaffold = Color(0xFF0D0A13);
  static const Color card = Color(0xFF1D1523);

  // Brand ──────────────────────────────────────────────────────────────────
  static const Color mudbrick = Color(0xFF8C452F);
  static const Color terracotta = Color(0xFFB85C38);
  static const Color terracottaLight = Color(0xFFD97A4A);
  static const Color crimson = Color(0xFFA61E32); // player red
  static const Color crimsonLight = Color(0xFFE2455A);
  static const Color gold = Color(0xFFE3B04B); // player gold / brass
  static const Color goldLight = Color(0xFFF5D98A);
  static const Color goldDark = Color(0xFFA97B25);
  static const Color nile = Color(0xFF1E6F73);
  static const Color nileLight = Color(0xFF48C2B4);
  static const Color palm = Color(0xFF3F7D55);
  static const Color parchment = Color(0xFFF3E4C8);
  static const Color sand = Color(0xFFD8B98A);

  // Player / board semantics ───────────────────────────────────────────────
  static const Color playerRed = crimsonLight;
  static const Color playerGold = gold;
  static const Color selection = nileLight;
  static const Color legalMove = Color(0xFF7FD1A3);
  static const Color lockedCell = Color(0xFF6E1A26);

  // Backwards-compatible aliases used by older widgets.
  static const Color redPrimary = crimson;
  static const Color redBright = crimsonLight;
  static const Color textOnGold = Color(0xFF21160A);
  static const Color textOnRed = Colors.white;

  // Feedback ───────────────────────────────────────────────────────────────
  static const Color success = nileLight;
  static const Color warning = gold;
  static const Color error = Color(0xFFEF5350);

  // Text ───────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFF6EEDF);
  static const Color textSecondary = Color(0xFFC4B5A2);
  static const Color textMuted = Color(0xFF8F8271);

  // Spacing scale 4/8/12/16/24/32
  static const double s4 = 4, s8 = 8, s12 = 12, s16 = 16, s24 = 24, s32 = 32;

  // Radii
  static const double r8 = 8, r12 = 12, r14 = 14, r16 = 16, r18 = 18, r20 = 20, r24 = 24;

  // Elevation
  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withAlpha((0x40 * 255).round()),
      blurRadius: 18,
      offset: const Offset(0, 8),
    ),
  ];
  static List<BoxShadow> goldGlow = [
    BoxShadow(
      color: gold.withAlpha((0x2E * 255).round()),
      blurRadius: 22,
      spreadRadius: 2,
    ),
  ];

  static const LinearGradient nightGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF161022), Color(0xFF0D0A13), Color(0xFF090711)],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient brassGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldLight, gold, goldDark],
    stops: [0.0, 0.55, 1.0],
  );

  static ThemeData theme() {
    final baseTheme = ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: scaffold,
      primaryColor: gold,
      fontFamily: 'Cairo',
      colorScheme: ColorScheme.fromSeed(
        seedColor: gold,
        primary: gold,
        onPrimary: textOnGold,
        secondary: nileLight,
        onSecondary: const Color(0xFF06201E),
        tertiary: terracottaLight,
        error: error,
        surface: surface,
        onSurface: textPrimary,
        brightness: Brightness.dark,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 44,
          height: 1.1,
          fontWeight: FontWeight.w900,
          color: textPrimary,
        ),
        displayMedium: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 34,
          height: 1.15,
          fontWeight: FontWeight.w800,
          color: textPrimary,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 24,
          height: 1.2,
          fontWeight: FontWeight.w800,
          color: goldLight,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        titleMedium: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 16,
          height: 1.45,
          color: textPrimary,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 14,
          height: 1.45,
          color: textSecondary,
        ),
        bodySmall: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 12,
          height: 1.4,
          color: textMuted,
        ),
        labelLarge: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: textOnGold,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: goldLight,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: goldLight,
        ),
      ),
      cardColor: card,
      dialogTheme: DialogTheme(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(r20),
          side: BorderSide(color: gold.withAlpha(90)),
        ),
        titleTextStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: goldLight,
        ),
        contentTextStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 14,
          height: 1.45,
          color: textPrimary,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceAlt,
        contentTextStyle: const TextStyle(
          fontFamily: 'Cairo',
          color: textPrimary,
        ),
        actionTextColor: goldLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(r12),
          side: BorderSide(color: gold.withAlpha(70)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF120D18),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        labelStyle: const TextStyle(color: textMuted),
        hintStyle: const TextStyle(color: textMuted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(r12),
          borderSide: BorderSide(color: Colors.white.withAlpha(26)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(r12),
          borderSide: const BorderSide(color: gold, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(r12),
          borderSide: const BorderSide(color: error),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: textOnGold,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(r14)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: goldLight,
          side: BorderSide(color: gold.withAlpha(160), width: 1.4),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(r14)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: goldLight,
          textStyle: const TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: gold.withAlpha(30),
        thickness: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: gold),
      useMaterial3: true,
    );

    return baseTheme;
  }

  // Helpers for WCAG-AA: gold on base passes ~8:1, red on parchment ~7:1.
  static bool isDark(Color c) =>
      ThemeData.estimateBrightnessForColor(c) == Brightness.dark;
}
