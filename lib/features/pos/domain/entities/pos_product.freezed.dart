// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_product.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PosProduct {

 String get id; String get name; int get salePriceMinor; int get costPriceMinor; double get quantityOnHand; bool get trackStock; String? get barcode; String? get sku; String get unitName;
/// Create a copy of PosProduct
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PosProductCopyWith<PosProduct> get copyWith => _$PosProductCopyWithImpl<PosProduct>(this as PosProduct, _$identity);

  /// Serializes this PosProduct to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PosProduct&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.salePriceMinor, salePriceMinor) || other.salePriceMinor == salePriceMinor)&&(identical(other.costPriceMinor, costPriceMinor) || other.costPriceMinor == costPriceMinor)&&(identical(other.quantityOnHand, quantityOnHand) || other.quantityOnHand == quantityOnHand)&&(identical(other.trackStock, trackStock) || other.trackStock == trackStock)&&(identical(other.barcode, barcode) || other.barcode == barcode)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.unitName, unitName) || other.unitName == unitName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,salePriceMinor,costPriceMinor,quantityOnHand,trackStock,barcode,sku,unitName);

@override
String toString() {
  return 'PosProduct(id: $id, name: $name, salePriceMinor: $salePriceMinor, costPriceMinor: $costPriceMinor, quantityOnHand: $quantityOnHand, trackStock: $trackStock, barcode: $barcode, sku: $sku, unitName: $unitName)';
}


}

/// @nodoc
abstract mixin class $PosProductCopyWith<$Res>  {
  factory $PosProductCopyWith(PosProduct value, $Res Function(PosProduct) _then) = _$PosProductCopyWithImpl;
@useResult
$Res call({
 String id, String name, int salePriceMinor, int costPriceMinor, double quantityOnHand, bool trackStock, String? barcode, String? sku, String unitName
});




}
/// @nodoc
class _$PosProductCopyWithImpl<$Res>
    implements $PosProductCopyWith<$Res> {
  _$PosProductCopyWithImpl(this._self, this._then);

  final PosProduct _self;
  final $Res Function(PosProduct) _then;

/// Create a copy of PosProduct
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? salePriceMinor = null,Object? costPriceMinor = null,Object? quantityOnHand = null,Object? trackStock = null,Object? barcode = freezed,Object? sku = freezed,Object? unitName = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,salePriceMinor: null == salePriceMinor ? _self.salePriceMinor : salePriceMinor // ignore: cast_nullable_to_non_nullable
as int,costPriceMinor: null == costPriceMinor ? _self.costPriceMinor : costPriceMinor // ignore: cast_nullable_to_non_nullable
as int,quantityOnHand: null == quantityOnHand ? _self.quantityOnHand : quantityOnHand // ignore: cast_nullable_to_non_nullable
as double,trackStock: null == trackStock ? _self.trackStock : trackStock // ignore: cast_nullable_to_non_nullable
as bool,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,sku: freezed == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String?,unitName: null == unitName ? _self.unitName : unitName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PosProduct].
extension PosProductPatterns on PosProduct {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PosProduct value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PosProduct() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PosProduct value)  $default,){
final _that = this;
switch (_that) {
case _PosProduct():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PosProduct value)?  $default,){
final _that = this;
switch (_that) {
case _PosProduct() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int salePriceMinor,  int costPriceMinor,  double quantityOnHand,  bool trackStock,  String? barcode,  String? sku,  String unitName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PosProduct() when $default != null:
return $default(_that.id,_that.name,_that.salePriceMinor,_that.costPriceMinor,_that.quantityOnHand,_that.trackStock,_that.barcode,_that.sku,_that.unitName);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int salePriceMinor,  int costPriceMinor,  double quantityOnHand,  bool trackStock,  String? barcode,  String? sku,  String unitName)  $default,) {final _that = this;
switch (_that) {
case _PosProduct():
return $default(_that.id,_that.name,_that.salePriceMinor,_that.costPriceMinor,_that.quantityOnHand,_that.trackStock,_that.barcode,_that.sku,_that.unitName);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int salePriceMinor,  int costPriceMinor,  double quantityOnHand,  bool trackStock,  String? barcode,  String? sku,  String unitName)?  $default,) {final _that = this;
switch (_that) {
case _PosProduct() when $default != null:
return $default(_that.id,_that.name,_that.salePriceMinor,_that.costPriceMinor,_that.quantityOnHand,_that.trackStock,_that.barcode,_that.sku,_that.unitName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PosProduct implements PosProduct {
  const _PosProduct({required this.id, required this.name, required this.salePriceMinor, required this.costPriceMinor, required this.quantityOnHand, required this.trackStock, this.barcode, this.sku, this.unitName = 'قطعة'});
  factory _PosProduct.fromJson(Map<String, dynamic> json) => _$PosProductFromJson(json);

@override final  String id;
@override final  String name;
@override final  int salePriceMinor;
@override final  int costPriceMinor;
@override final  double quantityOnHand;
@override final  bool trackStock;
@override final  String? barcode;
@override final  String? sku;
@override@JsonKey() final  String unitName;

/// Create a copy of PosProduct
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PosProductCopyWith<_PosProduct> get copyWith => __$PosProductCopyWithImpl<_PosProduct>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PosProductToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PosProduct&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.salePriceMinor, salePriceMinor) || other.salePriceMinor == salePriceMinor)&&(identical(other.costPriceMinor, costPriceMinor) || other.costPriceMinor == costPriceMinor)&&(identical(other.quantityOnHand, quantityOnHand) || other.quantityOnHand == quantityOnHand)&&(identical(other.trackStock, trackStock) || other.trackStock == trackStock)&&(identical(other.barcode, barcode) || other.barcode == barcode)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.unitName, unitName) || other.unitName == unitName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,salePriceMinor,costPriceMinor,quantityOnHand,trackStock,barcode,sku,unitName);

@override
String toString() {
  return 'PosProduct(id: $id, name: $name, salePriceMinor: $salePriceMinor, costPriceMinor: $costPriceMinor, quantityOnHand: $quantityOnHand, trackStock: $trackStock, barcode: $barcode, sku: $sku, unitName: $unitName)';
}


}

/// @nodoc
abstract mixin class _$PosProductCopyWith<$Res> implements $PosProductCopyWith<$Res> {
  factory _$PosProductCopyWith(_PosProduct value, $Res Function(_PosProduct) _then) = __$PosProductCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int salePriceMinor, int costPriceMinor, double quantityOnHand, bool trackStock, String? barcode, String? sku, String unitName
});




}
/// @nodoc
class __$PosProductCopyWithImpl<$Res>
    implements _$PosProductCopyWith<$Res> {
  __$PosProductCopyWithImpl(this._self, this._then);

  final _PosProduct _self;
  final $Res Function(_PosProduct) _then;

/// Create a copy of PosProduct
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? salePriceMinor = null,Object? costPriceMinor = null,Object? quantityOnHand = null,Object? trackStock = null,Object? barcode = freezed,Object? sku = freezed,Object? unitName = null,}) {
  return _then(_PosProduct(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,salePriceMinor: null == salePriceMinor ? _self.salePriceMinor : salePriceMinor // ignore: cast_nullable_to_non_nullable
as int,costPriceMinor: null == costPriceMinor ? _self.costPriceMinor : costPriceMinor // ignore: cast_nullable_to_non_nullable
as int,quantityOnHand: null == quantityOnHand ? _self.quantityOnHand : quantityOnHand // ignore: cast_nullable_to_non_nullable
as double,trackStock: null == trackStock ? _self.trackStock : trackStock // ignore: cast_nullable_to_non_nullable
as bool,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,sku: freezed == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String?,unitName: null == unitName ? _self.unitName : unitName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
