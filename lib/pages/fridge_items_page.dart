import "dart:async" show Timer;

import "package:flutter/material.dart";
import "package:flutter/services.dart";

import "package:smart_fridge/theme.dart";
import "package:smart_fridge/database/db_convert.dart";
import "package:smart_fridge/database/db_where_stmt.dart";
import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/storage/in_app_storage.dart";
import "package:smart_fridge/custom_widgets/number_range_formatter.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/helpers/date_helper.dart";
import "package:smart_fridge/models/fridge_item.dart";
import "package:smart_fridge/models/fridge_alert.dart";

class FridgeItemsPage extends StatefulWidget {
  const FridgeItemsPage({super.key});

  @override
  State<FridgeItemsPage> createState() => _FridgeItemsPageState();
}

class _FridgeItemsPageState extends State<FridgeItemsPage> {
  List<FridgeItem> fridgeItems = [];
  List<FridgeAlert> fridgeAlerts = [];
  bool isLoading = false;

  Timer? _timer;
  final updateInterval = const Duration(seconds: 10);

  @override
  void initState() {
    super.initState();
    _getItems(withLoading: true);

    // After update every `interval`, NOT show loading, so it will be like instant page update
    _timer = Timer.periodic(updateInterval, (timer) => _getItems());
  }

  Future<void> _getItems({bool withLoading = false}) async {
    try {
      if (withLoading) setState(() => isLoading = true);

      final todayDateStr = DbConvert.getStrDate(DateTime.now());

      // Get items that are not yet expired only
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

      // Get only active or in-progress alerts
      final alerts = await SmartDatabase.getData<FridgeAlert>({
        // FridgeAlert.fridgeId
        "FridgeId": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.equals,
          target: InAppStorage.fridgeId,
        ),
        // FridgeAlert.status
        "Status": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.notEquals,
          target: AlertStatus.fulfilled.toString(),
        ),
      });

      setState(() {
        // Sort items by name
        fridgeItems = items
          ..sort(
              (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

        // Set alerts
        fridgeAlerts = alerts;
      });
    } catch (e) {
      // In case of error - unset loaded items & alerts
      fridgeItems = [];
      fridgeAlerts = [];
    } finally {
      if (withLoading) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Fridge Items")),
      body: _getBody(),
    );
  }

  Widget _getBody() {
    if (isLoading) return Center(child: AppTheme.progressCircle);

    return Column(children: [
      Expanded(
          child: Stack(children: [
        SingleChildScrollView(
            child: Center(
                child: Column(children: [
          if (fridgeItems.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 100),
              child: Text("Fridge is empty"),
            )
          else
            for (final fridgeItem in fridgeItems)
              _FridgeItemWidget(
                item: fridgeItem,
                alert: fridgeAlerts
                    .where((a) => a.fridgeItemId == fridgeItem.id)
                    .firstOrNull,
                openItemDialog: openItemDialog,
              ),
        ]))),
        Positioned(
            bottom: 20,
            right: 20,
            child: ElevatedButton(
                onPressed: () => openItemDialog(context, "Add New Item", null),
                child: Row(children: [
                  Icon(Icons.add_outlined, size: 20, color: Colors.white),
                  Padding(
                    padding: const EdgeInsets.only(left: 5),
                    child: Text("Add Item"),
                  ),
                ])))
      ]))
    ]);
  }

  Future<void> openItemDialog(
      BuildContext context, String title, FridgeItem? fridgeItem) async {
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

  @override
  void dispose() {
    // Prevent timer being orphaned and related memory leaks
    _timer?.cancel();
    super.dispose();
  }
}

class _FridgeItemWidget extends StatefulWidget {
  const _FridgeItemWidget({
    required this.item,
    required this.alert,
    required this.openItemDialog,
  });

  final FridgeItem item;
  final FridgeAlert? alert;
  final Future<void> Function(BuildContext, String, FridgeItem?) openItemDialog;

  @override
  _FridgeItemWidgetState createState() => _FridgeItemWidgetState();
}

class _FridgeItemWidgetState extends State<_FridgeItemWidget> {
  late FridgeAlert? alert = widget.alert;
  bool isUpdating = false;

  Future<void> _updateDb(BuildContext context, FridgeItem item) async {
    final success = await SmartDatabase.updateSingleAttr<FridgeItem>(
        item.id, item.amount, "Amount");

    if (context.mounted && !success) {
      InAppNotification.showMessage(
        context,
        msg: "Unexcepted error happen during amount change",
        color: Colors.redAccent,
        duration: Duration(seconds: 2),
      );
    }

    if (item.amount <= item.alertAmount && alert == null) {
      // Amount reaches threshold value - create Alert
      final newAlert = FridgeAlert(
        id: 0, // New alert
        fridgeId: InAppStorage.fridgeId!,
        fridgeItemId: item.id,
        status: AlertStatus.active,
      );

      final alertCreatedSuccess =
          await SmartDatabase.insertData(newAlert) != null;
      if (context.mounted) {
        InAppNotification.showSuccessOrFailure(
          context,
          isSuccess: alertCreatedSuccess,
          successMsg: "Alert Has Been Created for this item",
          successColor: Colors.blueAccent,
          failureMsg: "Unexcepted error happen during alert creation",
        );
      }

      // Add alert to alerts list
      if (alertCreatedSuccess) alert = newAlert;
    }
  }

  Future<void> _updateItemAmount(FridgeItem item,
      {required bool isIncrement}) async {
    if (item.amount <= 0 && !isIncrement) {
      InAppNotification.showMessage(context,
          color: Colors.yellowAccent, msg: "Amount is already at minimum (0)");
      return;
    }

    setState(() => isUpdating = true);
    isIncrement ? item.amount++ : item.amount--;
    await _updateDb(context, item);
    setState(() => isUpdating = false);
  }

  IconButton _getButtonIcon(IconData icon, Future<void> Function() onPressed) {
    final iconColour =
        isUpdating ? Colors.green.shade200 : Colors.green.shade700;

    return IconButton(
      onPressed: isUpdating ? null : () async => await onPressed(),
      icon: Icon(icon, color: iconColour, size: 30),
    );
  }

  @override
  Widget build(BuildContext context) {
    // * widget.item.amount <= widget.item.alertAmount
    final alerted = alert?.status == AlertStatus.active;
    final alertInDelivery = alert?.status == AlertStatus.delivering;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: alertInDelivery
                  ? Colors.yellow
                  : alerted
                      ? Colors.red
                      : Colors.grey.withAlpha(128),
              blurRadius: 2,
              spreadRadius: 1,
            ),
          ],
        ),
        child: ListTile(
          title: Text(widget.item.name, style: TextStyle(fontSize: 18)),
          minLeadingWidth: 0,
          leading: Container(
            width: 5,
            decoration: BoxDecoration(
              color: alertInDelivery
                  ? Colors.yellow
                  : alerted
                      ? Colors.red
                      : Colors.green.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Amount: ${widget.item.amount} ${widget.item.amountType}",
                  style: TextStyle(fontSize: 12)),
              Text("Expires: ${DateHelper.dateToStr(widget.item.expiredOn)}",
                  style: TextStyle(fontSize: 12)),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min, // Prevent full width
            children: [
              _getButtonIcon(
                  Icons.remove_circle_rounded,
                  () async =>
                      await _updateItemAmount(widget.item, isIncrement: false)),
              _getButtonIcon(
                  Icons.add_circle_rounded,
                  () async =>
                      await _updateItemAmount(widget.item, isIncrement: true)),
              _getButtonIcon(
                  Icons.edit_outlined,
                  () async => await widget.openItemDialog(
                      context, "Update Item", widget.item)),
            ],
          ),
        ),
      ),
    );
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

  AmountType amountType = AmountType.kg;

  @override
  void initState() {
    super.initState();

    if (widget.selectedItem != null) {
      nameController.text = widget.selectedItem!.name;
      expiresOnController.text =
          DateHelper.dateToStr(widget.selectedItem!.expiredOn);
      amountController.text = widget.selectedItem!.amount.toString();
      alertAmountController.text = widget.selectedItem!.alertAmount.toString();
      amountType = widget.selectedItem!.amountType;
    }
  }

  Future<void> _selectExpiresOn(BuildContext context) async {
    final now = DateTime.now();
    final prevDate = expiresOnController.text.isNotEmpty
        ? DateHelper.strToDate(expiresOnController.text)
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
      setState(() => expiresOnController.text = DateHelper.dateToStr(picked));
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
      fridgeId: InAppStorage.fridgeId!,
      name: name,
      expiredOn: DateHelper.strToDate(expiresOn),
      insertedOn: isUpdate ? widget.selectedItem!.insertedOn : DateTime.now(),
      amount: int.parse(amount),
      alertAmount: int.parse(alertAmount),
      amountType: amountType,
    );

    final success = isUpdate
        ? await SmartDatabase.updateData(item)
        : await SmartDatabase.insertData(item) != null;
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
            readOnly: true,
            onTap: () => _selectExpiresOn(context),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                    "Inserted on ${DateHelper.dateToStr(widget.selectedItem?.insertedOn ?? DateTime.now())}")),
          ),
          SizedBox(height: 20),
          Row(
            children: [
              SizedBox(
                width: 100,
                child: TextField(
                  controller: amountController,
                  decoration: InputDecoration(
                    labelText: "Amount",
                    counterText: "",
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 3,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    NumberRangeFormatter(minValue: 0, maxValue: 999)
                  ],
                ),
              ),
              SizedBox(width: 20),
              DropdownMenu<AmountType>(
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
                dropdownMenuEntries: AmountType.values
                    .map(
                      (option) => DropdownMenuEntry<AmountType>(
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
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
          SizedBox(height: 20),
          // TODO: Add hint for users to explain that alert will be send when amount reaches or becomes lower than `value`.
          TextField(
            controller: alertAmountController,
            decoration: InputDecoration(
              labelText: "Reminder Amount",
              counterText: "",
            ),
            keyboardType: TextInputType.number,
            maxLength: 3,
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
              style: AppTheme.buttonStyle["secondary"],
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
