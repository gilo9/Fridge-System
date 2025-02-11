import "package:flutter/material.dart";
import "package:smart_fridge/notifications/in_app_notification_widget.dart";

abstract class InAppNotification {
  static void showSuccessOrFailure(
    BuildContext context, {
    required bool isSuccess,
    String successMsg = "Success",
    String failureMsg = "Failure",
    Color successColor = Colors.greenAccent,
    Color failureColor = Colors.redAccent,
    Duration duration = const Duration(seconds: 1),
    // If required, TextStyle may be added
  }) {
    if (isSuccess) {
      InAppNotification.showMessage(
        context,
        msg: successMsg,
        color: successColor,
        duration: duration,
      );
    } else {
      InAppNotification.showMessage(
        context,
        msg: failureMsg,
        color: failureColor,
        duration: duration,
      );
    }
  }

  static void showMessage(
    BuildContext context, {
    required String msg,
    required Color color,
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
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Container(
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: InAppNotificationWidget(
                      fullDuration: duration,
                      child: Text(
                        msg,
                        style: textStyle,
                        textAlign: TextAlign.center,
                      ),
                    ),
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
