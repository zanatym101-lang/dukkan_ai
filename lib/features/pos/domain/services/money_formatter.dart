import 'package:intl/intl.dart';

final class MoneyFormatter {
  MoneyFormatter({String locale = 'ar_EG', String symbol = 'ج.م'})
    : _format = NumberFormat.currency(
        locale: locale,
        symbol: symbol,
        decimalDigits: 2,
      );

  final NumberFormat _format;

  String formatMinor(int minorUnits) {
    return _format.format(minorUnits / 100);
  }
}
