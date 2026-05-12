// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pos_product.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PosProduct _$PosProductFromJson(Map<String, dynamic> json) => _PosProduct(
  id: json['id'] as String,
  name: json['name'] as String,
  salePriceMinor: (json['salePriceMinor'] as num).toInt(),
  costPriceMinor: (json['costPriceMinor'] as num).toInt(),
  quantityOnHand: (json['quantityOnHand'] as num).toDouble(),
  trackStock: json['trackStock'] as bool,
  barcode: json['barcode'] as String?,
  sku: json['sku'] as String?,
  unitName: json['unitName'] as String? ?? 'قطعة',
);

Map<String, dynamic> _$PosProductToJson(_PosProduct instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'salePriceMinor': instance.salePriceMinor,
      'costPriceMinor': instance.costPriceMinor,
      'quantityOnHand': instance.quantityOnHand,
      'trackStock': instance.trackStock,
      'barcode': instance.barcode,
      'sku': instance.sku,
      'unitName': instance.unitName,
    };
