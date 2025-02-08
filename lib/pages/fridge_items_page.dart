import "dart:async" show Timer;

import "package:flutter/services.dart";
import "package:intl/intl.dart";
import "package:flutter/material.dart";
import "package:smart_fridge/custom_widgets/number_range_formatter.dart";
import "package:smart_fridge/database/db_where_stmt.dart";

import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/helpers/datetime_helper.dart";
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
    final alerted = fridgeItem.amount <= fridgeItem.alertAmount;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: alerted ? Colors.red : Colors.grey.withAlpha(128),
              blurRadius: 2,
              spreadRadius: 1,
            ),
          ],
        ),
        child: ListTile(
          title: Text(fridgeItem.name, style: TextStyle(fontSize: 18)),
          minLeadingWidth: 0,
          leading: Container(
            width: 5,
            decoration: BoxDecoration(
              color: alerted ? Colors.red : Colors.green.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Amount: ${fridgeItem.amount} ${fridgeItem.amountType}",
                  style: TextStyle(fontSize: 12)),
              Text("Expires: ${DatetimeHelper.dateToStr(fridgeItem.expiredOn)}",
                  style: TextStyle(fontSize: 12)),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min, // Prevent full width
            children: [
              IconButton(
                onPressed: () => _decreaseItemAmount(fridgeItem),
                icon: Icon(Icons.remove_circle_rounded,
                    color: Colors.green.shade700, size: 30),
              ),
              IconButton(
                onPressed: () => _increaseItemAmount(fridgeItem),
                icon: Icon(Icons.add_circle_rounded,
                    color: Colors.green.shade700, size: 30),
              ),
              IconButton(
                onPressed: () => openItemDialog("Update Item", fridgeItem),
                icon: Icon(Icons.edit_outlined,
                    color: Colors.green.shade700, size: 30),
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

    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              SingleChildScrollView(
                child: Center(
                  child: Column(
                    children: [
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
              ),
              Positioned(
                bottom: 20,
                right: 20,
                child: ElevatedButton(
                  onPressed: () => openItemDialog("Add New Item", null),
                  child: Row(
                    children: [
                      Icon(Icons.add_outlined, size: 20, color: Colors.white),
                      Padding(
                        padding: const EdgeInsets.only(left: 5),
                        child: Text("Add Item"),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // TODO: Apply for all app bars
        shadowColor: Colors.white,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text(
          "Fridge Items",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.green,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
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
  final TextEditingController alertAmountController = TextEditingController();

  late final bool isUpdate = widget.selectedItem != null;

  AmountTypeEnum amountType = AmountTypeEnum.kg;

  @override
  void initState() {
    super.initState();

    if (widget.selectedItem != null) {
      nameController.text = widget.selectedItem!.name;
      expiresOnController.text =
          DatetimeHelper.dateToStr(widget.selectedItem!.expiredOn);
      amountController.text = widget.selectedItem!.amount.toString();
      alertAmountController.text = widget.selectedItem!.alertAmount.toString();
      amountType = widget.selectedItem!.amountType;
    }
  }

  Future<void> _selectExpiresOn(BuildContext context) async {
    final now = DateTime.now();
    final prevDate = expiresOnController.text.isNotEmpty
        ? DatetimeHelper.strToDate(expiresOnController.text)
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
      setState(
          () => expiresOnController.text = DatetimeHelper.dateToStr(picked));
    }
  }

  Future<void> _onSave(BuildContext context) async {
    final name = nameController.text.trim();
    final expiresOn = expiresOnController.text;
    final amount = amountController.text;
    final alertAmount = alertAmountController.text;

    if (name.isEmpty ||
        expiresOn.isEmpty ||
        amount.isEmpty ||
        alertAmount.isEmpty) {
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
      expiredOn: DatetimeHelper.strToDate(expiresOn),
      insertedOn: isUpdate ? widget.selectedItem!.insertedOn : DateTime.now(),
      amount: int.parse(amount),
      alertAmount: int.parse(alertAmount),
      amountType: amountType,
    );

    final success = isUpdate
        ? await SmartDatabase.updateData(item)
        : await SmartDatabase.insertData(item);
    if (!context.mounted) return;

    // TODO: currently `Fail` part is triggered during Update if nothing was updated
    InAppNotification.showSuccessOrFailure(
      context,
      isSuccess: success,
      // successMsg: "Item has been updated",
      failureMsg: "Something went wrong",
    );
    if (success) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      title: Text(
        widget.title,
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nameController,
            decoration: InputDecoration(labelText: "Name"),
          ),
          SizedBox(height: 20),
          TextField(
            controller: expiresOnController,
            decoration: InputDecoration(
              labelText: "Expires On",
              suffixIcon: Icon(Icons.calendar_today_rounded),
            ),
            onTap: () => _selectExpiresOn(context),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                    "Inserted on ${DatetimeHelper.dateToStr(widget.selectedItem?.insertedOn ?? DateTime.now())}")),
          ),
          SizedBox(height: 20),
          Row(
            children: [
              SizedBox(
                width: 100,
                child: TextField(
                  controller: amountController,
                  decoration: InputDecoration(labelText: "Amount"),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    NumberRangeFormatter(minValue: 0, maxValue: 999)
                  ],
                ),
              ),
              SizedBox(width: 20),
              DropdownMenu<AmountTypeEnum>(
                menuStyle: MenuStyle(
                  padding: WidgetStateProperty.fromMap(
                      {WidgetState.any: EdgeInsets.zero}),
                  side: WidgetStateProperty.fromMap(
                    {WidgetState.any: BorderSide(color: Colors.green.shade900)},
                  ),
                ),
                initialSelection: amountType,
                onSelected: (newValue) {
                  setState(() {
                    if (newValue != null) amountType = newValue;
                  });
                },
                dropdownMenuEntries: AmountTypeEnum.values
                    .map((option) => DropdownMenuEntry<AmountTypeEnum>(
                          value: option,
                          label: option.toString(),
                          style: ButtonStyle(
                            shape: WidgetStateProperty.fromMap({
                              WidgetState.any: RoundedRectangleBorder(
                                side: BorderSide(
                                    color: Colors.green.shade900, width: 0.5),
                              ),
                            }),
                            backgroundColor: WidgetStateProperty.fromMap({
                              WidgetState.focused: Colors.green.shade200,
                              WidgetState.any: Colors.green.shade100,
                            }),
                            padding: WidgetStateProperty.fromMap(
                                {WidgetState.any: EdgeInsets.only(left: 10)}),
                            visualDensity: VisualDensity.compact,
                          ),
                        ))
                    .toList(),
              ),
            ],
          ),
          SizedBox(height: 20),
          // TODO: Add hint for users to explain that alert will be send when amount reaches or becomes lower than `value`.
          TextField(
            controller: alertAmountController,
            decoration: InputDecoration(labelText: "Reminder Amount"),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              NumberRangeFormatter(minValue: 0, maxValue: 999)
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
              style: ElevatedButton.styleFrom(
                side: BorderSide(color: Colors.green, width: 2),
                backgroundColor: Colors.white,
                foregroundColor: Colors.green,
              ),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () => _onSave(context),
              child: Text(isUpdate ? "Save" : "Create"),
            ),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    expiresOnController.dispose();
    amountController.dispose();
    alertAmountController.dispose();
    super.dispose();
  }
}
