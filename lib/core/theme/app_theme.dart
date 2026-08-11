import 'package:flutter/material.dart';

class AppTheme {
  // Premium Color Palette
  static const Color emeraldGreen = Color(0xFF1B5E20); // Deeper, more luxurious emerald
  static const Color mintAccent = Color(0xFF4CAF50);
  static const Color crispWhite = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF9FBF9); // Softer background
  static const Color darkText = Color(0xFF1A1A1A);
  static const Color deepCharcoal = Color(0xFF0B130D); // Sleek dark mode background

  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: emeraldGreen,
      scaffoldBackgroundColor: offWhite,
      colorScheme: const ColorScheme.light(
        primary: emeraldGreen,
        secondary: mintAccent,
        surface: crispWhite,
        error: Colors.redAccent,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: darkText,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: darkText,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(color: darkText),
      ),
      cardTheme: CardThemeData(
        color: crispWhite,
        elevation: 12,
        shadowColor: emeraldGreen.withOpacity(0.15), // Elegant subtle shadow
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24), // Modern roundness
        ),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: emeraldGreen,
        foregroundColor: crispWhite,
        elevation: 12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: emeraldGreen,
          foregroundColor: crispWhite,
          elevation: 6,
          shadowColor: emeraldGreen.withOpacity(0.4),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24), // Pill shape for premium feel
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: crispWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: Colors.grey[200]!, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: Colors.grey[200]!, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: emeraldGreen, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: darkText, fontWeight: FontWeight.w800, letterSpacing: -0.5),
        titleLarge: TextStyle(color: darkText, fontWeight: FontWeight.w700, letterSpacing: -0.2),
        bodyLarge: TextStyle(color: darkText, fontWeight: FontWeight.w500),
        bodyMedium: TextStyle(color: darkText, fontWeight: FontWeight.w400),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      primaryColor: emeraldGreen,
      scaffoldBackgroundColor: deepCharcoal,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: emeraldGreen,
        secondary: mintAccent,
        surface: Color(0xFF152218), // Slightly lighter than background
        error: Colors.redAccent,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: crispWhite,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: crispWhite,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(color: crispWhite),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF152218),
        elevation: 16,
        shadowColor: Colors.black.withOpacity(0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: emeraldGreen,
        foregroundColor: crispWhite,
        elevation: 12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: emeraldGreen,
          foregroundColor: crispWhite,
          elevation: 6,
          shadowColor: Colors.black45,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1A291D), // Dark input field
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: emeraldGreen, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: crispWhite, fontWeight: FontWeight.w800, letterSpacing: -0.5),
        titleLarge: TextStyle(color: crispWhite, fontWeight: FontWeight.w700, letterSpacing: -0.2),
        bodyLarge: TextStyle(color: crispWhite, fontWeight: FontWeight.w500),
        bodyMedium: TextStyle(color: crispWhite, fontWeight: FontWeight.w400),
      ),
    );
  }
}
