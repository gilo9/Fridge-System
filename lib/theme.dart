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
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red),
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red, width: 2),
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      labelStyle: TextStyle(color: Colors.black),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: Colors.green.shade200,
      selectionColor: Colors.green.shade100,
      selectionHandleColor: Colors.green.shade900,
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

  // Widgets //
  static const progressCircle = CircularProgressIndicator(
    strokeWidth: 10,
    // Colors.blueGrey.shade300
    color: Color.fromRGBO(144, 164, 174, 1),
    strokeCap: StrokeCap.round,
  );

  static ShaderMask getGradientIcon(
    IconData icon, {
    double size = 128,
    // Colors.green.shade300
    Color leftColourGradient = const Color.fromRGBO(129, 199, 132, 1),
    // Colors.cyan.shade700
    Color rightColourGradient = const Color.fromRGBO(0, 151, 167, 1),
    // The `iconColor` colour is applied to like full icon, so it gets combined with all gradient components
    Color iconColor = Colors.white,
  }) =>
      ShaderMask(
        shaderCallback: (s) =>
            LinearGradient(colors: [leftColourGradient, rightColourGradient])
                .createShader(Rect.fromLTWH(0, 0, s.width, s.height)),
        child: Icon(icon, size: size, color: iconColor),
      );
}
