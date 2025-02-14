import "dart:io";

import "package:flutter/material.dart";

import "package:smart_fridge/notifications/in_app_notification.dart";

class FileHelper {
  static Future<void> dowloadFile(
    BuildContext context, {
    required String fileName,
    required String fileContent,
  }) async {
    if (Platform.isAndroid) {
      // Use Android `Dowload` folder
      final dowloadsDir = "/storage/emulated/0/Download";
      if (!await Directory(dowloadsDir).exists()) {
        if (context.mounted) {
          InAppNotification.showMessage(
            context,
            msg: "`Download` folder not found",
            color: Colors.red,
            duration: Duration(seconds: 2),
          );
        }
        return;
      }

      // Get the `File`
      final file = File("$dowloadsDir/$fileName");
      final fileExisted = await file.exists();

      try {
        // Write (/overwrite) into the file
        await file.writeAsString(fileContent);
      } on PathAccessException catch (e) {
        if (context.mounted) {
          InAppNotification.showMessage(
            context,
            msg:
                "Error occured, likely due to new app version.\n`${e.message}`",
            color: Colors.red,
            duration: Duration(seconds: 3),
          );
        }
        return;
      }

      // Show success message
      if (context.mounted) {
        InAppNotification.showMessage(
          context,
          msg:
              "File $fileName was ${fileExisted ? "updated" : "saved"} in `Download` folder",
          color: Colors.greenAccent,
          duration: Duration(seconds: 2),
        );
      }
    } else {
      // For now, only Android platform allowed downloads
      InAppNotification.showMessage(
        context,
        msg: "Non-Android platform not implemented",
        color: Colors.red,
      );
    }
  }
}
