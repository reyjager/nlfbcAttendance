import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF0b436a);

  static ThemeData get theme {
    return ThemeData(
      primarySwatch: MaterialColor(0xFF0b436a, {
        50: Color(0xFFe2eef5),
        100: Color(0xFFb8d4e6),
        200: Color(0xFF8ab8d5),
        300: Color(0xFF5c9bc4),
        400: Color(0xFF3a86b7),
        500: Color(0xFF0b436a),
        600: Color(0xFF0a3d61),
        700: Color(0xFF083456),
        800: Color(0xFF062c4c),
        900: Color(0xFF031e3a),
      }),
      primaryColor: primaryColor,
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w500,
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(color: primaryColor),
        headlineMedium: TextStyle(color: primaryColor),
        headlineSmall: TextStyle(color: primaryColor),
        titleLarge: TextStyle(color: primaryColor),
        titleMedium: TextStyle(color: primaryColor),
        titleSmall: TextStyle(color: primaryColor),
        bodyLarge: TextStyle(color: primaryColor),
        bodyMedium: TextStyle(color: primaryColor),
        bodySmall: TextStyle(color: primaryColor),
        labelLarge: TextStyle(color: primaryColor),
        labelMedium: TextStyle(color: primaryColor),
        labelSmall: TextStyle(color: primaryColor),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: primaryColor),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: primaryColor),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        labelStyle: TextStyle(color: primaryColor),
        hintStyle: TextStyle(color: primaryColor),
        helperStyle: TextStyle(color: primaryColor),
      ),
      listTileTheme: const ListTileThemeData(
        titleTextStyle: TextStyle(color: primaryColor),
        subtitleTextStyle: TextStyle(color: primaryColor),
      ),
      dialogTheme: const DialogThemeData(
        titleTextStyle: TextStyle(color: primaryColor),
        contentTextStyle: TextStyle(color: primaryColor),
      ),
    );
  }
}
