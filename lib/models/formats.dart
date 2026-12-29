import 'package:intl/intl.dart';

/// Reads a typed amount, with a dot or a comma for the decimals.
/// Returns null when it is not a positive number.
double? parseAmount(String? text) {
  final amount = double.tryParse((text ?? '').trim().replaceAll(',', '.'));
  return amount != null && amount.isFinite && amount > 0 ? amount : null;
}

final _small = NumberFormat('0.####')..significantDigits = 4;

/// Two decimals, or four significant digits below 1 so it never shows as 0.
String formatMoney(double value) => value > 0 && value < 1
    ? _small.format(value)
    : NumberFormat('#,##0.00').format(value);

String formatRate(double value) => value > 0 && value < 1
    ? _small.format(value)
    : NumberFormat('#,##0.0000').format(value);

String formatDate(DateTime date) => DateFormat('d MMM yyyy').format(date);
