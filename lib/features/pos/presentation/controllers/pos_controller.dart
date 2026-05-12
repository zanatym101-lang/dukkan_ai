import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/id_generator.dart';
import '../../../../events/services/event_bus.dart';
import '../../../stores/providers/store_context_providers.dart';
import '../../domain/entities/checkout_request.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/pos_cart.dart';
import '../../domain/entities/pos_product.dart';
import '../../domain/entities/sale_result.dart';
import '../../domain/services/cart_engine.dart';
import '../../providers/pos_providers.dart';

final posCartControllerProvider = NotifierProvider<PosCartController, PosCart>(
  PosCartController.new,
);

final class PosCartController extends Notifier<PosCart> {
  @override
  PosCart build() => PosCart.empty();

  void addProduct(PosProduct product) {
    state = CartEngine.addItem(state, product);
  }

  void removeProduct(String productId) {
    state = CartEngine.removeItem(state, productId);
  }

  void updateQuantity(String productId, double quantity) {
    state = CartEngine.updateQuantity(state, productId, quantity);
  }

  void applyItemDiscount(String productId, int discountMinor) {
    state = CartEngine.applyItemDiscount(state, productId, discountMinor);
  }

  void applyCartDiscount(int discountMinor) {
    state = CartEngine.applyCartDiscount(state, discountMinor);
  }

  void setPayment(PaymentMethod method, int amountMinor) {
    state = CartEngine.setPayment(state, method, amountMinor);
  }

  void clearCart() {
    state = CartEngine.clear(state);
  }
}

final posCheckoutControllerProvider =
    NotifierProvider<PosCheckoutController, AsyncValue<SaleResult?>>(
      PosCheckoutController.new,
    );

final class PosCheckoutController extends Notifier<AsyncValue<SaleResult?>> {
  final _idGenerator = const IdGenerator();

  @override
  AsyncValue<SaleResult?> build() => const AsyncData(null);

  Future<void> processCheckout() async {
    final cart = ref.read(posCartControllerProvider);
    final store = ref
        .read(currentStoreProvider)
        .when(
          data: (store) => store,
          error: (error, stackTrace) => null,
          loading: () => null,
        );
    if (store == null || cart.isEmpty) {
      return;
    }

    state = const AsyncLoading();
    final request = CheckoutRequest(
      storeId: store.id,
      cart: cart,
      idempotencyKey: _idGenerator.newId(),
    );

    final result = await ref.read(processSaleCheckoutProvider).call(request);
    result.when(
      success: (sale) {
        ref
            .read(eventBusProvider)
            .publish(
              'SaleCreated',
              payload: {'sale_id': sale.saleId, 'store_id': store.id},
            );
        if (cart.paidMinor > 0) {
          ref
              .read(eventBusProvider)
              .publish(
                'PaymentReceived',
                payload: {
                  'sale_id': sale.saleId,
                  'amount_minor': cart.paidMinor,
                },
              );
        }
        ref
            .read(eventBusProvider)
            .publish(
              'StockDecreased',
              payload: {'sale_id': sale.saleId, 'store_id': store.id},
            );
        if (cart.dueMinor > 0) {
          ref
              .read(eventBusProvider)
              .publish(
                'CustomerDebtUpdated',
                payload: {'sale_id': sale.saleId, 'due_minor': cart.dueMinor},
              );
        }
        ref.read(posCartControllerProvider.notifier).clearCart();
        state = AsyncData(sale);
      },
      failure: (failure) {
        state = AsyncError(failure, StackTrace.current);
      },
    );
  }

  void reset() {
    state = const AsyncData(null);
  }
}
