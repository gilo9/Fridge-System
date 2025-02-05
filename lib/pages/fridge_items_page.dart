import "dart:async" show Timer;

import "package:flutter/services.dart";
import "package:intl/intl.dart";
import "package:flutter/material.dart";
import "package:smart_fridge/database/db_where_stmt.dart";

import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/models/fridge_item.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/storage/in_app_storage.dart";

class FridgeItemsPage extends StatefulWidget {
  const FridgeItemsPage({super.key});

  @override
  State<FridgeItemsPage> createState() => _FridgeItemsPageState();
}

class _FridgeItemsPageState extends State<FridgeItemsPage> {
  List<FridgeItem> fridgeItems = [];
  bool isLoading = false;

  Timer? _timer;
  final updateInterval = const Duration(seconds: 10);

  @override
  void initState() {
    super.initState();
    _getItems();
    _timer = Timer.periodic(updateInterval, (timer) => _getItems());
  }

  Future<void> _getItems() async {
    try {
      // setState(() => isLoading = true);

      final todayDateStr = DateFormat("yyyy-MM-dd").format(DateTime.now());
      final items = await SmartDatabase.getData<FridgeItem>({
        // FridgeItem.fridgeId
        "FridgeId": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.equals,
          target: InAppStorage.fridgeId,
        ),
        // FridgeItem.expiredOn
        "ExpiredOn": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.moreOrEqual,
          target: todayDateStr,
        ),
      });

      setState(() {
        // Sort by name
        fridgeItems = items
          ..sort(
              (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      });
    } catch (e) {
      // In case of error - unset loaded items
      fridgeItems = [];
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _updateDb(BuildContext context, FridgeItem item) async {
    final success = await SmartDatabase.updateSingleAttr<FridgeItem>(
        item.id, item.amount, "Amount");

    if (context.mounted) {
      InAppNotification.showSuccessOrFailure(context, isSuccess: success);
    }
  }

  Future<void> _increaseItemAmount(FridgeItem item, {int amount = 1}) async {
    // TODO: any maximum limits?

    setState(() => item.amount += amount);
    await _updateDb(context, item);
  }

  Future<void> _decreaseItemAmount(FridgeItem item, {int amount = 1}) async {
    if (item.amount <= 0) {
      InAppNotification.showMessage(context,
          color: Colors.yellowAccent, msg: "Amount is already at minimum (0)");
      return;
    }

    setState(() => item.amount -= amount);
    await _updateDb(context, item);
  }

  Future<void> openItemDialog(String title, FridgeItem? fridgeItem) async {
    return showDialog<bool?>(
      context: context,
      // Not allow to click outside of the popup to close it
      barrierDismissible: false,
      // Make background just a little darker
      barrierColor: Colors.black.withAlpha(64),
      builder: (context) =>
          _CreateNewItemDialog(title: title, selectedItem: fridgeItem),
    ).then((added) {
      if (added == true) _getItems();
    });
  }

  Widget _getFridgeItemCard(FridgeItem fridgeItem) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withAlpha(128),
              blurRadius: 5,
              spreadRadius: 2,
            ),
          ],
        ),
        child: ListTile(
          title: Text(fridgeItem.name),
          subtitle:
              Text("Amount: ${fridgeItem.amount} ${fridgeItem.amountType}"),
          trailing: Row(
            mainAxisSize: MainAxisSize.min, // Prevent full width
            children: [
              IconButton(
                onPressed: () => _increaseItemAmount(fridgeItem),
                icon: Icon(Icons.add_circle_outline_rounded,
                    color: Colors.cyan.shade800, size: 32),
              ),
              IconButton(
                onPressed: () => _decreaseItemAmount(fridgeItem),
                icon: Icon(Icons.remove_circle_outline_rounded,
                    color: Colors.cyan.shade800, size: 32),
              ),
              IconButton(
                onPressed: () => openItemDialog("Update Item", fridgeItem),
                icon: Icon(Icons.question_mark_rounded,
                    color: Colors.cyan.shade800, size: 32),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _getBody() {
    if (isLoading) {
      return Center(
        child: const CircularProgressIndicator(
          strokeWidth: 10,
          color: Colors.blueGrey,
          strokeCap: StrokeCap.round,
        ),
      );
    }

    return SingleChildScrollView(
      child: Center(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ElevatedButton(
                  onPressed: () => openItemDialog("Add New Item", null),
                  child: Text("Add New Item")),
            ),
            if (fridgeItems.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 100),
                child: Text("Fridge is empty :("),
              )
            else
              for (final fridgeItem in fridgeItems)
                _getFridgeItemCard(fridgeItem)
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        title: Text("Fridge Items"),
        centerTitle: true,
      ),
      body: _getBody(),
    );
  }

  @override
  void dispose() {
    // Prevent timer being orphaned and related memory leaks
    _timer?.cancel();
    super.dispose();
  }
}

class _CreateNewItemDialog extends StatefulWidget {
  const _CreateNewItemDialog({required this.title, required this.selectedItem});

  final String title;
  final FridgeItem? selectedItem;

  @override
  _CreateNewItemDialogState createState() => _CreateNewItemDialogState();
}

class _CreateNewItemDialogState extends State<_CreateNewItemDialog> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController expiresOnController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  late final bool isUpdate = widget.selectedItem != null;
  final dateFormat = DateFormat("dd/MM/yyyy");

  bool isLitres = false;

  @override
  void initState() {
    super.initState();

    if (widget.selectedItem != null) {
      nameController.text = widget.selectedItem!.name;
      expiresOnController.text =
          dateFormat.format(widget.selectedItem!.expiredOn);
      amountController.text = widget.selectedItem!.amount.toString();
      isLitres = widget.selectedItem!.isLitres;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    expiresOnController.dispose();
    amountController.dispose();
    super.dispose();
  }

  Future<void> _selectExpiresOn(BuildContext context) async {
    final now = DateTime.now();
    final prevDate = expiresOnController.text.isNotEmpty
        ? dateFormat.parse(expiresOnController.text)
        : null;

    final DateTime? picked = await showDatePicker(
      context: context,
      barrierColor: Colors.transparent,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      initialDate: prevDate ?? now,
      firstDate: now,
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() => expiresOnController.text = dateFormat.format(picked));
    }
  }

  Widget _buildRadioButton(bool value, String text) {
    return InkWell(
      onTap: () => setState(() => isLitres = value),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: SizedBox(
        width: 100,
        child: Row(
          children: [
            Radio<bool>(
              value: value,
              groupValue: isLitres,
              fillColor: WidgetStateColor.fromMap(
                  {WidgetState.any: Colors.cyan.shade800}),
              onChanged: (_) => setState(() => isLitres = value),
            ),
            Text(text),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title, textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 240,
            child: TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: "Name *"),
            ),
          ),
          SizedBox(height: 10),
          SizedBox(
            width: 240,
            child: TextField(
              controller: expiresOnController,
              decoration: InputDecoration(
                labelText: "Expires On *",
                suffixIcon: Icon(Icons.calendar_today_rounded),
              ),
              onTap: () => _selectExpiresOn(context),
            ),
          ),
          SizedBox(height: 10),
          Row(
            children: [
              SizedBox(
                width: 100,
                child: TextField(
                  controller: amountController,
                  decoration: InputDecoration(labelText: "Amount *"),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    _NumberRangeFormatter(min: 0, max: 999)
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRadioButton(false, "Kg"),
                    _buildRadioButton(true, "Litres"),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ElevatedButton(
              onPressed: Navigator.of(context).pop,
              style: ButtonStyle(
                  backgroundColor: WidgetStateColor.fromMap(
                      {WidgetState.any: Colors.white38})),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final expiresOn = expiresOnController.text;
                final amount = amountController.text;

                if (name.isEmpty || expiresOn.isEmpty || amount.isEmpty) {
                  InAppNotification.showMessage(context,
                      msg: "Please fill all the fields",
                      color: Colors.yellowAccent,
                      duration: Duration(seconds: 2));
                  return;
                }

                final item = FridgeItem(
                  id: isUpdate ? widget.selectedItem!.id : 0,
                  fridgeId: InAppStorage.fridgeId,
                  name: name,
                  expiredOn: dateFormat.parse(expiresOn),
                  insertedOn: isUpdate
                      ? widget.selectedItem!.insertedOn
                      : DateTime.now(),
                  amount: int.parse(amount),
                  isLitres: isLitres,
                );

                final success = isUpdate
                    ? await SmartDatabase.updateData(item)
                    : await SmartDatabase.insertData(item);
                if (!context.mounted) return;

                // TODO: currently `Fail` part is triggered during Update if nothing was updated
                InAppNotification.showSuccessOrFailure(context,
                    isSuccess: success, failureMsg: "Something went wrong");
                if (success) Navigator.of(context).pop(true);
              },
              style: ButtonStyle(
                  backgroundColor: WidgetStateColor.fromMap(
                      {WidgetState.any: Colors.cyan.shade800})),
              child: Text(isUpdate ? "Save" : "Create"),
            ),
          ],
        ),
      ],
    );
  }
}

class _NumberRangeFormatter extends TextInputFormatter {
  const _NumberRangeFormatter({required this.min, required this.max});
  final int min;
  final int max;

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue;

    final int? value = int.tryParse(newValue.text);
    if (value == null) return oldValue;
    if (value < min) return TextEditingValue(text: min.toString());
    if (value > max) return TextEditingValue(text: max.toString());

    return newValue;
  }
}
