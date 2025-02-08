import "package:flutter/material.dart";

abstract class AppTheme {
  static final theme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: AppBarTheme(
      shadowColor: Colors.white,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.green,
        fontSize: 24,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(style: buttonStyle["primary"]),
    inputDecorationTheme: InputDecorationTheme(
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.green),
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.green, width: 2),
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      labelStyle: TextStyle(color: Colors.black),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: Colors.blueGrey,
      selectionColor: Colors.black12,
      selectionHandleColor: Colors.cyan.shade900,
    ),
  );

  static final buttonStyle = {
    "primary": ElevatedButton.styleFrom(
      backgroundColor: Colors.green,
      foregroundColor: Colors.white,
    ),
    "secondary": ElevatedButton.styleFrom(
      side: BorderSide(color: Colors.green, width: 2),
      backgroundColor: Colors.white,
      foregroundColor: Colors.green,
    ),
  };

  static const progressCircle = CircularProgressIndicator(
    strokeWidth: 10,
    color: Colors.blueGrey,
    strokeCap: StrokeCap.round,
  );
}
