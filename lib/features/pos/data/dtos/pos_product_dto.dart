import '../../domain/entities/pos_product.dart';

final class PosProductDto {
  const PosProductDto({
    required this.id,
    required this.name,
    required this.salePriceMinor,
    required this.costPriceMinor,
    required this.quantityOnHand,
    required this.trackStock,
    required this.unitName,
    this.barcode,
    this.sku,
  });

  factory PosProductDto.fromJson(Map<String, Object?> json) {
    final stockRows = json['product_stock_balances'];
    final stockBalance = stockRows is List<Object?> && stockRows.isNotEmpty
        ? stockRows.first as Map<String, Object?>
        : const <String, Object?>{};

    return PosProductDto(
      id: json['id'] as String,
      name: json['name_ar'] as String,
      salePriceMinor: _numericToMinor(json['sale_price']),
      costPriceMinor: _numericToMinor(json['cost_price']),
      quantityOnHand: _numericToDouble(stockBalance['quantity_on_hand']),
      trackStock: json['track_stock'] as bool? ?? true,
      unitName: json['unit_name'] as String? ?? 'قطعة',
      barcode: json['barcode'] as String?,
      sku: json['sku'] as String?,
    );
  }

  final String id;
  final String name;
  final int salePriceMinor;
  final int costPriceMinor;
  final double quantityOnHand;
  final bool trackStock;
  final String unitName;
  final String? barcode;
  final String? sku;

  PosProduct toDomain() {
    return PosProduct(
      id: id,
      name: name,
      salePriceMinor: salePriceMinor,
      costPriceMinor: costPriceMinor,
      quantityOnHand: quantityOnHand,
      trackStock: trackStock,
      unitName: unitName,
      barcode: barcode,
      sku: sku,
    );
  }

  static int _numericToMinor(Object? value) {
    return (_numericToDouble(value) * 100).round();
  }

  static double _numericToDouble(Object? value) {
    return switch (value) {
      final num numeric => numeric.toDouble(),
      final String text => double.tryParse(text) ?? 0,
      _ => 0,
    };
  }
}
