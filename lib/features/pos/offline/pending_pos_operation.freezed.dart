// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pending_pos_operation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PendingPosOperation {

 String get id; CheckoutRequest get request; DateTime get createdAt; PendingPosOperationStatus get status; int get retryCount; String? get lastError;
/// Create a copy of PendingPosOperation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingPosOperationCopyWith<PendingPosOperation> get copyWith => _$PendingPosOperationCopyWithImpl<PendingPosOperation>(this as PendingPosOperation, _$identity);

  /// Serializes this PendingPosOperation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingPosOperation&&(identical(other.id, id) || other.id == id)&&(identical(other.request, request) || other.request == request)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.retryCount, retryCount) || other.retryCount == retryCount)&&(identical(other.lastError, lastError) || other.lastError == lastError));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,request,createdAt,status,retryCount,lastError);

@override
String toString() {
  return 'PendingPosOperation(id: $id, request: $request, createdAt: $createdAt, status: $status, retryCount: $retryCount, lastError: $lastError)';
}


}

/// @nodoc
abstract mixin class $PendingPosOperationCopyWith<$Res>  {
  factory $PendingPosOperationCopyWith(PendingPosOperation value, $Res Function(PendingPosOperation) _then) = _$PendingPosOperationCopyWithImpl;
@useResult
$Res call({
 String id, CheckoutRequest request, DateTime createdAt, PendingPosOperationStatus status, int retryCount, String? lastError
});


$CheckoutRequestCopyWith<$Res> get request;

}
/// @nodoc
class _$PendingPosOperationCopyWithImpl<$Res>
    implements $PendingPosOperationCopyWith<$Res> {
  _$PendingPosOperationCopyWithImpl(this._self, this._then);

  final PendingPosOperation _self;
  final $Res Function(PendingPosOperation) _then;

/// Create a copy of PendingPosOperation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? request = null,Object? createdAt = null,Object? status = null,Object? retryCount = null,Object? lastError = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as CheckoutRequest,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PendingPosOperationStatus,retryCount: null == retryCount ? _self.retryCount : retryCount // ignore: cast_nullable_to_non_nullable
as int,lastError: freezed == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of PendingPosOperation
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CheckoutRequestCopyWith<$Res> get request {
  
  return $CheckoutRequestCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}


/// Adds pattern-matching-related methods to [PendingPosOperation].
extension PendingPosOperationPatterns on PendingPosOperation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PendingPosOperation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PendingPosOperation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PendingPosOperation value)  $default,){
final _that = this;
switch (_that) {
case _PendingPosOperation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PendingPosOperation value)?  $default,){
final _that = this;
switch (_that) {
case _PendingPosOperation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  CheckoutRequest request,  DateTime createdAt,  PendingPosOperationStatus status,  int retryCount,  String? lastError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PendingPosOperation() when $default != null:
return $default(_that.id,_that.request,_that.createdAt,_that.status,_that.retryCount,_that.lastError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  CheckoutRequest request,  DateTime createdAt,  PendingPosOperationStatus status,  int retryCount,  String? lastError)  $default,) {final _that = this;
switch (_that) {
case _PendingPosOperation():
return $default(_that.id,_that.request,_that.createdAt,_that.status,_that.retryCount,_that.lastError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  CheckoutRequest request,  DateTime createdAt,  PendingPosOperationStatus status,  int retryCount,  String? lastError)?  $default,) {final _that = this;
switch (_that) {
case _PendingPosOperation() when $default != null:
return $default(_that.id,_that.request,_that.createdAt,_that.status,_that.retryCount,_that.lastError);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PendingPosOperation implements PendingPosOperation {
  const _PendingPosOperation({required this.id, required this.request, required this.createdAt, this.status = PendingPosOperationStatus.pending, this.retryCount = 0, this.lastError});
  factory _PendingPosOperation.fromJson(Map<String, dynamic> json) => _$PendingPosOperationFromJson(json);

@override final  String id;
@override final  CheckoutRequest request;
@override final  DateTime createdAt;
@override@JsonKey() final  PendingPosOperationStatus status;
@override@JsonKey() final  int retryCount;
@override final  String? lastError;

/// Create a copy of PendingPosOperation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingPosOperationCopyWith<_PendingPosOperation> get copyWith => __$PendingPosOperationCopyWithImpl<_PendingPosOperation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PendingPosOperationToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingPosOperation&&(identical(other.id, id) || other.id == id)&&(identical(other.request, request) || other.request == request)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.retryCount, retryCount) || other.retryCount == retryCount)&&(identical(other.lastError, lastError) || other.lastError == lastError));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,request,createdAt,status,retryCount,lastError);

@override
String toString() {
  return 'PendingPosOperation(id: $id, request: $request, createdAt: $createdAt, status: $status, retryCount: $retryCount, lastError: $lastError)';
}


}

/// @nodoc
abstract mixin class _$PendingPosOperationCopyWith<$Res> implements $PendingPosOperationCopyWith<$Res> {
  factory _$PendingPosOperationCopyWith(_PendingPosOperation value, $Res Function(_PendingPosOperation) _then) = __$PendingPosOperationCopyWithImpl;
@override @useResult
$Res call({
 String id, CheckoutRequest request, DateTime createdAt, PendingPosOperationStatus status, int retryCount, String? lastError
});


@override $CheckoutRequestCopyWith<$Res> get request;

}
/// @nodoc
class __$PendingPosOperationCopyWithImpl<$Res>
    implements _$PendingPosOperationCopyWith<$Res> {
  __$PendingPosOperationCopyWithImpl(this._self, this._then);

  final _PendingPosOperation _self;
  final $Res Function(_PendingPosOperation) _then;

/// Create a copy of PendingPosOperation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? request = null,Object? createdAt = null,Object? status = null,Object? retryCount = null,Object? lastError = freezed,}) {
  return _then(_PendingPosOperation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as CheckoutRequest,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PendingPosOperationStatus,retryCount: null == retryCount ? _self.retryCount : retryCount // ignore: cast_nullable_to_non_nullable
as int,lastError: freezed == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of PendingPosOperation
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CheckoutRequestCopyWith<$Res> get request {
  
  return $CheckoutRequestCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}

// dart format on
