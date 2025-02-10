import "package:smart_fridge/models/fridge_item.dart";

// Will be used to add order items and fulfill orders.
class OrderItem {
  OrderItem({
    required this.name,
    required this.amount,
    this.amountDelivered = 0,
    required this.amountType,
    this.expiresOn,
  });

  final String name;

  // Amount to be ordered
  int amount;

  // Actual Amount delivered
  int amountDelivered;

  final AmountType amountType;

  // Add `expiresOn` date to this obj, used only during delivery page
  DateTime? expiresOn;

  // TO & FROM Json
  Map<String, dynamic> toJson() {
    return {
      "Name": name,
      "Amount": amount,
      "AmountType": amountType.toString(),
    };
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      name: json["Name"],
      amount: json["Amount"],
      amountType: AmountType.fromStr(json["AmountType"]),
    );
  }
}
