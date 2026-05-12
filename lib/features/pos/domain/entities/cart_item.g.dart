// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CartItem _$CartItemFromJson(Map<String, dynamic> json) => _CartItem(
  product: PosProduct.fromJson(json['product'] as Map<String, dynamic>),
  quantity: (json['quantity'] as num?)?.toDouble() ?? 1,
  discountMinor: (json['discountMinor'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$CartItemToJson(_CartItem instance) => <String, dynamic>{
  'product': instance.product,
  'quantity': instance.quantity,
  'discountMinor': instance.discountMinor,
};
