import '../entities/receipt.dart';
import 'money_formatter.dart';

final class ReceiptService {
  ReceiptService({MoneyFormatter? moneyFormatter})
    : _money = moneyFormatter ?? MoneyFormatter();

  final MoneyFormatter _money;

  String buildThermalText(ReceiptDocument receipt) {
    final buffer = StringBuffer()
      ..writeln(receipt.storeName)
      ..writeln('Sale: ${receipt.saleId}')
      ..writeln('------------------------');

    for (final line in receipt.lines) {
      buffer.writeln(
        '${line.name} x${line.quantity} ${_money.formatMinor(line.totalMinor)}',
      );
    }

    buffer
      ..writeln('------------------------')
      ..writeln('Total: ${_money.formatMinor(receipt.totalMinor)}')
      ..writeln('Paid: ${_money.formatMinor(receipt.paidMinor)}')
      ..writeln('Due: ${_money.formatMinor(receipt.dueMinor)}');

    return buffer.toString();
  }

  Future<List<int>> buildPdfBytes(ReceiptDocument receipt) async {
    // TODO: Add pdf package implementation behind this stable API.
    return buildThermalText(receipt).codeUnits;
  }
}
