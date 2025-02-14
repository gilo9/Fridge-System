import "package:flutter/material.dart";

abstract class AppTheme {
  static final theme = ThemeData(
    useMaterial3: true,
    // Default background color - White
    scaffoldBackgroundColor: Colors.white,
    // Style the appbar to follow the provided designs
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
    // Update TextFields to follow the provided designs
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
    // Improve default `selection` colour to follow overall style
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: Colors.green.shade200,
      selectionColor: Colors.green.shade100,
      selectionHandleColor: Colors.green.shade900,
    ),
    // Use `primary` elevated button style by default
    elevatedButtonTheme: ElevatedButtonThemeData(style: buttonStyle["primary"]),
    // Use White color as default background
    dialogTheme: DialogTheme(backgroundColor: Colors.white),
  );

  // Colour blind theme (RGB)
  static final colourBlindTheme = ThemeData(
    useMaterial3: true,
    // Default background color - White
    scaffoldBackgroundColor: Colors.white,
    // Style the appbar to follow the provided designs
    appBarTheme: AppBarTheme(
      shadowColor: Colors.white,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.blue.shade700,
        fontSize: 24,
      ),
    ),
    // Update TextFields to follow the provided designs
    inputDecorationTheme: InputDecorationTheme(
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.blue.shade700),
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.blue),
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.blue, width: 2),
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      labelStyle: TextStyle(color: Colors.black),
    ),
    // Improve default `selection` colour to follow overall style
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: Colors.blue.shade400,
      selectionColor: Colors.blue.shade200,
      selectionHandleColor: Colors.blue.shade800,
    ),
    // Use `primary` elevated button style by default
    elevatedButtonTheme:
        ElevatedButtonThemeData(style: buttonStyle["colorBlindPrimary"]),
    // Use White color as default background
    dialogTheme: DialogTheme(backgroundColor: Colors.white),
  );

  // Button style options
  // `primary` - greene button with white text
  // `secondary` - white button with green text (and green border)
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
    "colorBlindPrimary": ElevatedButton.styleFrom(
      backgroundColor: Colors.lightBlue,
      foregroundColor: Colors.white,
    ),
  };

  // Default Widgets //

  // Default loader
  static const progressCircle = CircularProgressIndicator(
    strokeWidth: 10,
    // Colors.blueGrey.shade300
    color: Color.fromRGBO(144, 164, 174, 1),
    strokeCap: StrokeCap.round,
  );

  // Get gradient-coloured icon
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
