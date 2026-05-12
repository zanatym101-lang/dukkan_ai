import 'package:freezed_annotation/freezed_annotation.dart';

import 'cart_item.dart';
import 'payment_allocation.dart';

part 'pos_cart.freezed.dart';
part 'pos_cart.g.dart';

@freezed
abstract class PosCart with _$PosCart {
  const PosCart._();

  const factory PosCart({
    @Default(<CartItem>[]) List<CartItem> items,
    @Default(<PaymentAllocation>[]) List<PaymentAllocation> payments,
    @Default(0) int cartDiscountMinor,
    String? customerId,
    String? note,
  }) = _PosCart;

  factory PosCart.empty() => const PosCart();

  factory PosCart.fromJson(Map<String, dynamic> json) =>
      _$PosCartFromJson(json);

  bool get isEmpty => items.isEmpty;

  int get subtotalMinor {
    return items.fold(0, (sum, item) => sum + item.grossMinor);
  }

  int get itemDiscountMinor {
    return items.fold(0, (sum, item) => sum + item.discountMinor);
  }

  int get totalDiscountMinor {
    return itemDiscountMinor + cartDiscountMinor;
  }

  int get totalMinor =>
      (subtotalMinor - totalDiscountMinor).clamp(0, subtotalMinor);

  int get paidMinor {
    return payments.fold(0, (sum, payment) => sum + payment.amountMinor);
  }

  int get dueMinor => (totalMinor - paidMinor).clamp(0, totalMinor);

  int get profitMinor {
    final lineProfit = items.fold(0, (sum, item) => sum + item.profitMinor);
    return lineProfit - cartDiscountMinor;
  }
}
