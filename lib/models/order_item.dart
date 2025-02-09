import "package:smart_fridge/models/fridge_item.dart";

// Will be used to add order items and fulfill orders.
class OrderItem {
  OrderItem({
    required this.name,
    required this.amount,
    required this.amountType,
  });

  final String name;

  // Amount to be ordered/delivered
  int amount; // not final to allow quick edits

  final AmountType amountType;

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
