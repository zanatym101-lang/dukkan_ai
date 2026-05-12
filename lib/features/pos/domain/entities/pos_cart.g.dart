// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pos_cart.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PosCart _$PosCartFromJson(Map<String, dynamic> json) => _PosCart(
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <CartItem>[],
  payments:
      (json['payments'] as List<dynamic>?)
          ?.map((e) => PaymentAllocation.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PaymentAllocation>[],
  cartDiscountMinor: (json['cartDiscountMinor'] as num?)?.toInt() ?? 0,
  customerId: json['customerId'] as String?,
  note: json['note'] as String?,
);

Map<String, dynamic> _$PosCartToJson(_PosCart instance) => <String, dynamic>{
  'items': instance.items,
  'payments': instance.payments,
  'cartDiscountMinor': instance.cartDiscountMinor,
  'customerId': instance.customerId,
  'note': instance.note,
};
