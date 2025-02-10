import "package:flutter/services.dart";

class NumberRangeFormatter extends TextInputFormatter {
  const NumberRangeFormatter({required this.minValue, required this.maxValue});
  final int minValue;
  final int maxValue;

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return TextEditingValue(text: minValue.toString());

    final int? number = int.tryParse(newValue.text);
    if (number == null) return oldValue;
    if (number < minValue) return TextEditingValue(text: minValue.toString());
    if (number > maxValue) return TextEditingValue(text: maxValue.toString());

    return TextEditingValue(text: number.toString());
  }
}
