import "package:flutter/material.dart";
import "package:smart_fridge/theme.dart";

// It is possible to make class abstract and attributes - static, but kept as general class due to more stability and easier use
class Loader {
  Loader({this.maxDuration = const Duration(seconds: 10)});

  // Max duration of loading (stop loading after `x` time in case of errors or operations taking too long)
  // Default - 10 secs, can be set during constructor
  Duration maxDuration;
  bool isShowing = false;

  void show(BuildContext context) {
    if (isShowing) return;

    isShowing = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      // Make background just a little darker
      barrierColor: Colors.black.withAlpha(32),
      builder: (context) => Center(child: AppTheme.progressCircle),
    );

    // Check for max duration and close it in any case
    Future.delayed(maxDuration, () {
      if (isShowing && context.mounted) hide(context);
    });
  }

  void hide(BuildContext context) {
    if (!isShowing) return;

    isShowing = false;
    Navigator.pop(context);
  }
}
