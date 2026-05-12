// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkout_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CheckoutRequest _$CheckoutRequestFromJson(Map<String, dynamic> json) =>
    _CheckoutRequest(
      storeId: json['storeId'] as String,
      cart: PosCart.fromJson(json['cart'] as Map<String, dynamic>),
      allowNegativeStock: json['allowNegativeStock'] as bool? ?? false,
      idempotencyKey: json['idempotencyKey'] as String?,
    );

Map<String, dynamic> _$CheckoutRequestToJson(_CheckoutRequest instance) =>
    <String, dynamic>{
      'storeId': instance.storeId,
      'cart': instance.cart,
      'allowNegativeStock': instance.allowNegativeStock,
      'idempotencyKey': instance.idempotencyKey,
    };
