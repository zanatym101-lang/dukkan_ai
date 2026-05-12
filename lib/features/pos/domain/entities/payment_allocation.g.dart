// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_allocation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PaymentAllocation _$PaymentAllocationFromJson(Map<String, dynamic> json) =>
    _PaymentAllocation(
      method: $enumDecode(_$PaymentMethodEnumMap, json['method']),
      amountMinor: (json['amountMinor'] as num).toInt(),
      reference: json['reference'] as String?,
    );

Map<String, dynamic> _$PaymentAllocationToJson(_PaymentAllocation instance) =>
    <String, dynamic>{
      'method': _$PaymentMethodEnumMap[instance.method]!,
      'amountMinor': instance.amountMinor,
      'reference': instance.reference,
    };

const _$PaymentMethodEnumMap = {
  PaymentMethod.cash: 'cash',
  PaymentMethod.wallet: 'wallet',
  PaymentMethod.bank: 'bank',
  PaymentMethod.debt: 'debt',
};
