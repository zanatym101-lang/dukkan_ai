// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_cart.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PosCart {

 List<CartItem> get items; List<PaymentAllocation> get payments; int get cartDiscountMinor; String? get customerId; String? get note;
/// Create a copy of PosCart
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PosCartCopyWith<PosCart> get copyWith => _$PosCartCopyWithImpl<PosCart>(this as PosCart, _$identity);

  /// Serializes this PosCart to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PosCart&&const DeepCollectionEquality().equals(other.items, items)&&const DeepCollectionEquality().equals(other.payments, payments)&&(identical(other.cartDiscountMinor, cartDiscountMinor) || other.cartDiscountMinor == cartDiscountMinor)&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),const DeepCollectionEquality().hash(payments),cartDiscountMinor,customerId,note);

@override
String toString() {
  return 'PosCart(items: $items, payments: $payments, cartDiscountMinor: $cartDiscountMinor, customerId: $customerId, note: $note)';
}


}

/// @nodoc
abstract mixin class $PosCartCopyWith<$Res>  {
  factory $PosCartCopyWith(PosCart value, $Res Function(PosCart) _then) = _$PosCartCopyWithImpl;
@useResult
$Res call({
 List<CartItem> items, List<PaymentAllocation> payments, int cartDiscountMinor, String? customerId, String? note
});




}
/// @nodoc
class _$PosCartCopyWithImpl<$Res>
    implements $PosCartCopyWith<$Res> {
  _$PosCartCopyWithImpl(this._self, this._then);

  final PosCart _self;
  final $Res Function(PosCart) _then;

/// Create a copy of PosCart
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? payments = null,Object? cartDiscountMinor = null,Object? customerId = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CartItem>,payments: null == payments ? _self.payments : payments // ignore: cast_nullable_to_non_nullable
as List<PaymentAllocation>,cartDiscountMinor: null == cartDiscountMinor ? _self.cartDiscountMinor : cartDiscountMinor // ignore: cast_nullable_to_non_nullable
as int,customerId: freezed == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PosCart].
extension PosCartPatterns on PosCart {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PosCart value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PosCart() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PosCart value)  $default,){
final _that = this;
switch (_that) {
case _PosCart():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PosCart value)?  $default,){
final _that = this;
switch (_that) {
case _PosCart() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CartItem> items,  List<PaymentAllocation> payments,  int cartDiscountMinor,  String? customerId,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PosCart() when $default != null:
return $default(_that.items,_that.payments,_that.cartDiscountMinor,_that.customerId,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CartItem> items,  List<PaymentAllocation> payments,  int cartDiscountMinor,  String? customerId,  String? note)  $default,) {final _that = this;
switch (_that) {
case _PosCart():
return $default(_that.items,_that.payments,_that.cartDiscountMinor,_that.customerId,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CartItem> items,  List<PaymentAllocation> payments,  int cartDiscountMinor,  String? customerId,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _PosCart() when $default != null:
return $default(_that.items,_that.payments,_that.cartDiscountMinor,_that.customerId,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PosCart extends PosCart {
  const _PosCart({final  List<CartItem> items = const <CartItem>[], final  List<PaymentAllocation> payments = const <PaymentAllocation>[], this.cartDiscountMinor = 0, this.customerId, this.note}): _items = items,_payments = payments,super._();
  factory _PosCart.fromJson(Map<String, dynamic> json) => _$PosCartFromJson(json);

 final  List<CartItem> _items;
@override@JsonKey() List<CartItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  List<PaymentAllocation> _payments;
@override@JsonKey() List<PaymentAllocation> get payments {
  if (_payments is EqualUnmodifiableListView) return _payments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_payments);
}

@override@JsonKey() final  int cartDiscountMinor;
@override final  String? customerId;
@override final  String? note;

/// Create a copy of PosCart
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PosCartCopyWith<_PosCart> get copyWith => __$PosCartCopyWithImpl<_PosCart>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PosCartToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PosCart&&const DeepCollectionEquality().equals(other._items, _items)&&const DeepCollectionEquality().equals(other._payments, _payments)&&(identical(other.cartDiscountMinor, cartDiscountMinor) || other.cartDiscountMinor == cartDiscountMinor)&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_payments),cartDiscountMinor,customerId,note);

@override
String toString() {
  return 'PosCart(items: $items, payments: $payments, cartDiscountMinor: $cartDiscountMinor, customerId: $customerId, note: $note)';
}


}

/// @nodoc
abstract mixin class _$PosCartCopyWith<$Res> implements $PosCartCopyWith<$Res> {
  factory _$PosCartCopyWith(_PosCart value, $Res Function(_PosCart) _then) = __$PosCartCopyWithImpl;
@override @useResult
$Res call({
 List<CartItem> items, List<PaymentAllocation> payments, int cartDiscountMinor, String? customerId, String? note
});




}
/// @nodoc
class __$PosCartCopyWithImpl<$Res>
    implements _$PosCartCopyWith<$Res> {
  __$PosCartCopyWithImpl(this._self, this._then);

  final _PosCart _self;
  final $Res Function(_PosCart) _then;

/// Create a copy of PosCart
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? payments = null,Object? cartDiscountMinor = null,Object? customerId = freezed,Object? note = freezed,}) {
  return _then(_PosCart(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CartItem>,payments: null == payments ? _self._payments : payments // ignore: cast_nullable_to_non_nullable
as List<PaymentAllocation>,cartDiscountMinor: null == cartDiscountMinor ? _self.cartDiscountMinor : cartDiscountMinor // ignore: cast_nullable_to_non_nullable
as int,customerId: freezed == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
