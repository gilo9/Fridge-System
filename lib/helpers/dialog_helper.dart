import "package:flutter/material.dart";
import "package:smart_fridge/theme.dart";

class DialogHelper {
  static Future<void> logoutPopup(BuildContext context, bool didPop) async {
    // Do nothing if already exited the page
    if (didPop) return;

    bool? toLogout = await showDialog<bool>(
      context: context,
      // Make background just a little darker
      barrierColor: Colors.black.withAlpha(64),
      builder: (context) => AlertDialog(
        title: Text("Logout?"),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(false),
                style: AppTheme.buttonStyle["secondary"],
                child: Text("No"),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text("Yes"),
              ),
            ],
          ),
        ],
      ),
    );

    if (toLogout == true && context.mounted) {
      Navigator.of(context).pop();
    }
  }
}
