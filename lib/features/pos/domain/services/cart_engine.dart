import '../entities/cart_item.dart';
import '../entities/payment_allocation.dart';
import '../entities/payment_method.dart';
import '../entities/pos_cart.dart';
import '../entities/pos_product.dart';

final class CartEngine {
  const CartEngine._();

  static PosCart addItem(PosCart cart, PosProduct product) {
    final index = cart.items.indexWhere(
      (item) => item.product.id == product.id,
    );
    if (index == -1) {
      return cart.copyWith(
        items: [
          ...cart.items,
          CartItem(product: product),
        ],
      );
    }

    final items = [...cart.items];
    final existing = items[index];
    items[index] = existing.copyWith(quantity: existing.quantity + 1);
    return cart.copyWith(items: items);
  }

  static PosCart removeItem(PosCart cart, String productId) {
    return cart.copyWith(
      items: cart.items.where((item) => item.product.id != productId).toList(),
    );
  }

  static PosCart updateQuantity(
    PosCart cart,
    String productId,
    double quantity,
  ) {
    if (quantity <= 0) {
      return removeItem(cart, productId);
    }

    return cart.copyWith(
      items: [
        for (final item in cart.items)
          if (item.product.id == productId)
            item.copyWith(quantity: quantity)
          else
            item,
      ],
    );
  }

  static PosCart applyItemDiscount(
    PosCart cart,
    String productId,
    int discountMinor,
  ) {
    return cart.copyWith(
      items: [
        for (final item in cart.items)
          if (item.product.id == productId)
            item.copyWith(
              discountMinor: discountMinor.clamp(0, item.grossMinor),
            )
          else
            item,
      ],
    );
  }

  static PosCart applyCartDiscount(PosCart cart, int discountMinor) {
    final maxDiscount = cart.subtotalMinor - cart.itemDiscountMinor;
    return cart.copyWith(
      cartDiscountMinor: discountMinor.clamp(0, maxDiscount),
    );
  }

  static PosCart setPayment(
    PosCart cart,
    PaymentMethod method,
    int amountMinor, {
    String? reference,
  }) {
    final filtered = cart.payments
        .where((payment) => payment.method != method)
        .toList();

    if (amountMinor <= 0) {
      return cart.copyWith(payments: filtered);
    }

    return cart.copyWith(
      payments: [
        ...filtered,
        PaymentAllocation(
          method: method,
          amountMinor: amountMinor.clamp(0, cart.totalMinor),
          reference: reference,
        ),
      ],
    );
  }

  static PosCart clear(PosCart cart) => PosCart.empty();
}
