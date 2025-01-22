import "package:flutter/material.dart";
import "package:smart_fridge/notifications/in_app_notification_widget.dart";

abstract class InAppNotification {
  static void showMessage(
    BuildContext context, {
    required String msg,
    Color color = Colors.greenAccent,
    Duration duration = const Duration(seconds: 1),
    TextStyle? textStyle,
  }) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) {
        return Positioned(
          top: 150,
          width: 400,
          child: Material(
            color: Colors.transparent,
            child: Center(
              child: Container(
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: InAppNotificationWidget(
                    fullDuration: duration,
                    child: Text(msg, style: textStyle),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(overlayEntry);

    // Remove it after a few seconds
    Future.delayed(duration, () => overlayEntry.remove());
  }
}
