import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DesignConstants {
  // Midnight & Neon Palette (Dark)
  static const Color primaryColor = Color(0xFFBB86FC); // Neon Purple
  static const Color secondaryColor = Color(0xFF03DAC6); // Teal
  static const Color backgroundColor = Color(0xFF0A0E21); // Deep Navy/Black
  static const Color surfaceColor = Color(0xFF1D1E33); // Card Background
  static const Color errorColor = Color(0xFFCF6679);
  static const Color onPrimary = Colors.black;
  static const Color onBackground = Colors.white;
  static const Color onSurface = Colors.white70;

  // Light Palette
  static const Color primaryColorLight = Color(0xFF6200EE);
  static const Color secondaryColorLight = Color(0xFF03DAC6);
  static const Color backgroundColorLight = Color(0xFFF5F5F7);
  static const Color surfaceColorLight = Colors.white;
  static const Color onBackgroundLight = Colors.black87;
  static const Color onSurfaceLight = Colors.black54;

  // Typography - Inter
  static TextStyle get titleStyle => GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.bold,
      );

  static TextStyle get bodyStyle => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.normal,
      );

  static TextStyle get subtitleStyle => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w300,
      );

  // Animations
  static const Duration defaultDuration = Duration(milliseconds: 800);
  static const Curve defaultCurve = Curves.easeInOut;

  // Spacing
  static const double horizontalPadding = 24.0;
  static const double verticalPadding = 16.0;

  static ThemeData getDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: secondaryColor,
        surface: surfaceColor,
        onSurface: onSurface,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
        titleLarge: titleStyle.copyWith(color: onBackground),
        bodyMedium: bodyStyle.copyWith(color: onSurface),
        bodySmall: subtitleStyle.copyWith(color: onSurface.withOpacity(0.5)),
      ),
    );
  }

  static ThemeData getLightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: backgroundColorLight,
      colorScheme: const ColorScheme.light(
        primary: primaryColorLight,
        secondary: secondaryColorLight,
        surface: surfaceColorLight,
        onSurface: onSurfaceLight,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme).copyWith(
        titleLarge: titleStyle.copyWith(color: onBackgroundLight),
        bodyMedium: bodyStyle.copyWith(color: onSurfaceLight),
        bodySmall: subtitleStyle.copyWith(color: onSurfaceLight.withOpacity(0.5)),
      ),
    );
  }
}
