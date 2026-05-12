import 'package:freezed_annotation/freezed_annotation.dart';

import 'pos_product.dart';

part 'cart_item.freezed.dart';
part 'cart_item.g.dart';

@freezed
abstract class CartItem with _$CartItem {
  const CartItem._();

  const factory CartItem({
    required PosProduct product,
    @Default(1) double quantity,
    @Default(0) int discountMinor,
  }) = _CartItem;

  factory CartItem.fromJson(Map<String, dynamic> json) =>
      _$CartItemFromJson(json);

  int get grossMinor => (product.salePriceMinor * quantity).round();

  int get costMinor => (product.costPriceMinor * quantity).round();

  int get lineTotalMinor => (grossMinor - discountMinor).clamp(0, grossMinor);

  int get profitMinor => lineTotalMinor - costMinor;
}
