import 'package:freezed_annotation/freezed_annotation.dart';

part 'pos_product.freezed.dart';
part 'pos_product.g.dart';

@freezed
abstract class PosProduct with _$PosProduct {
  const factory PosProduct({
    required String id,
    required String name,
    required int salePriceMinor,
    required int costPriceMinor,
    required double quantityOnHand,
    required bool trackStock,
    String? barcode,
    String? sku,
    @Default('قطعة') String unitName,
  }) = _PosProduct;

  factory PosProduct.fromJson(Map<String, dynamic> json) =>
      _$PosProductFromJson(json);
}
