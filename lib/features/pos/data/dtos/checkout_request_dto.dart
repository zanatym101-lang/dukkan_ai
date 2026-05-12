import '../../domain/entities/checkout_request.dart';
import '../../domain/entities/payment_method.dart';

final class CheckoutRequestDto {
  const CheckoutRequestDto(this.request);

  final CheckoutRequest request;

  Map<String, Object?> toRpcParams() {
    return {
      'p_store_id': request.storeId,
      'p_items': [
        for (final item in request.cart.items)
          {
            'product_id': item.product.id,
            'quantity': item.quantity,
            'unit_price': item.product.salePriceMinor / 100,
            'discount_amount': item.discountMinor / 100,
          },
      ],
      'p_payments': [
        for (final payment in request.cart.payments)
          if (payment.method != PaymentMethod.debt)
            {
              'method': payment.method.rpcValue,
              'amount': payment.amountMinor / 100,
              if (payment.reference != null) 'reference': payment.reference,
            },
      ],
      'p_customer_id': request.cart.customerId,
      'p_discount_amount': request.cart.cartDiscountMinor / 100,
      'p_allow_negative_stock': request.allowNegativeStock,
      'p_idempotency_key': request.idempotencyKey,
    };
  }
}
