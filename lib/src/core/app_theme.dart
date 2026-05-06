import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData buildAppTheme() {
  const warmYellow = Color(0xFFFFDE42);
  const mossGreen = Color(0xFF4C5C2D);
  const deepOlive = Color(0xFF313E17);
  const darkInk = Color(0xFF1B0C0C);

  final scheme = ColorScheme.fromSeed(
    seedColor: warmYellow,
    brightness: Brightness.light,
    primary: mossGreen,
    onPrimary: Colors.white,
    secondary: warmYellow,
    onSecondary: darkInk,
    tertiary: deepOlive,
    onTertiary: Colors.white,
    surface: const Color(0xFFFFFCF1),
    onSurface: darkInk,
  );

  final baseTextTheme = Typography.blackMountainView;
  final displayTextStyle = GoogleFonts.lobster(
    color: darkInk,
    letterSpacing: 0.2,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: const Color(0xFFFFF8DD),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: const Color(0xFF313E17),
      elevation: 0,
      foregroundColor: Colors.white,
      titleTextStyle: displayTextStyle.copyWith(
        fontSize: 28,
        color: Colors.white,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white.withValues(alpha: 0.96),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: deepOlive.withValues(alpha: 0.12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.94),
      labelStyle: TextStyle(color: deepOlive),
      hintStyle: TextStyle(color: deepOlive.withValues(alpha: 0.65)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: deepOlive.withValues(alpha: 0.15)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: deepOlive.withValues(alpha: 0.15)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: mossGreen, width: 1.5),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: warmYellow.withValues(alpha: 0.25),
      selectedColor: mossGreen.withValues(alpha: 0.18),
      side: BorderSide.none,
      labelStyle: const TextStyle(
        color: darkInk,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white.withValues(alpha: 0.97),
      indicatorColor: warmYellow.withValues(alpha: 0.34),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.selected) ? deepOlive : darkInk,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? mossGreen : deepOlive,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: mossGreen,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: deepOlive,
        side: BorderSide(color: deepOlive.withValues(alpha: 0.24)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: darkInk,
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      behavior: SnackBarBehavior.floating,
    ),
    textTheme: baseTextTheme.copyWith(
      displayLarge: displayTextStyle.copyWith(fontSize: 40),
      displayMedium: displayTextStyle.copyWith(fontSize: 34),
      displaySmall: displayTextStyle.copyWith(fontSize: 30),
      headlineLarge: displayTextStyle.copyWith(fontSize: 34),
      headlineMedium: displayTextStyle.copyWith(fontSize: 30),
      headlineSmall: displayTextStyle.copyWith(fontSize: 26),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        color: darkInk,
        fontWeight: FontWeight.w800,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        color: darkInk,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(
        color: darkInk,
        height: 1.35,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        color: darkInk.withValues(alpha: 0.85),
        height: 1.32,
      ),
    ),
  );
}
