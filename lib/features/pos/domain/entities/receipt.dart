final class ReceiptLine {
  const ReceiptLine({
    required this.name,
    required this.quantity,
    required this.unitPriceMinor,
    required this.totalMinor,
  });

  final String name;
  final double quantity;
  final int unitPriceMinor;
  final int totalMinor;
}

final class ReceiptDocument {
  const ReceiptDocument({
    required this.storeName,
    required this.saleId,
    required this.createdAt,
    required this.lines,
    required this.totalMinor,
    required this.paidMinor,
    required this.dueMinor,
  });

  final String storeName;
  final String saleId;
  final DateTime createdAt;
  final List<ReceiptLine> lines;
  final int totalMinor;
  final int paidMinor;
  final int dueMinor;
}
