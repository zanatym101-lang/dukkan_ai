import 'package:freezed_annotation/freezed_annotation.dart';

import 'payment_method.dart';

part 'payment_allocation.freezed.dart';
part 'payment_allocation.g.dart';

@freezed
abstract class PaymentAllocation with _$PaymentAllocation {
  const factory PaymentAllocation({
    required PaymentMethod method,
    required int amountMinor,
    String? reference,
  }) = _PaymentAllocation;

  factory PaymentAllocation.fromJson(Map<String, dynamic> json) =>
      _$PaymentAllocationFromJson(json);
}
