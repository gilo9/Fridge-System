import "package:flutter/material.dart";

import "package:smart_fridge/theme.dart";
import "package:smart_fridge/helpers/date_helper.dart";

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

  static Future<void> selectDate(
    BuildContext context,
    TextEditingController controller, {
    void Function(DateTime)? onSelected,
    DateTime? initDate,
    DateTime? minDate,
    DateTime? maxDate,
  }) async {
    final now = DateTime.now();
    final prevDate = controller.text.isNotEmpty
        ? DateHelper.strToDate(controller.text)
        : null;

    final DateTime? picked = await showDatePicker(
      context: context,
      barrierColor: Colors.transparent,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      initialDate: prevDate ?? initDate ?? now,
      firstDate: minDate ?? now,
      lastDate: maxDate ?? DateTime(2100),
    );

    if (picked != null) {
      controller.text = DateHelper.dateToStr(picked);
      onSelected?.call(picked);
    }
  }
}
