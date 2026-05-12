import 'package:freezed_annotation/freezed_annotation.dart';

import 'pos_cart.dart';

part 'checkout_request.freezed.dart';
part 'checkout_request.g.dart';

@freezed
abstract class CheckoutRequest with _$CheckoutRequest {
  const factory CheckoutRequest({
    required String storeId,
    required PosCart cart,
    @Default(false) bool allowNegativeStock,
    String? idempotencyKey,
  }) = _CheckoutRequest;

  factory CheckoutRequest.fromJson(Map<String, dynamic> json) =>
      _$CheckoutRequestFromJson(json);
}
