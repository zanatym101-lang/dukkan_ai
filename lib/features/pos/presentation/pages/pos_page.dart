import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design_system/foundations/app_icons.dart';
import '../../../../design_system/foundations/app_spacing.dart';
import '../../../../design_system/widgets/app_button.dart';
import '../../../../design_system/widgets/app_card.dart';
import '../../../../design_system/widgets/app_search_field.dart';
import '../../../../design_system/widgets/app_section.dart';
import '../../../../events/services/event_bus.dart';
import '../../../../services/barcode/barcode_scanner_service.dart';
import '../../../../shared/presentation/layout/responsive_layout.dart';
import '../../../../shared/presentation/widgets/empty_state_view.dart';
import '../../../../shared/presentation/widgets/error_state_view.dart';
import '../../../../shared/presentation/widgets/loading_view.dart';
import '../../../stores/providers/store_context_providers.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/pos_cart.dart';
import '../../domain/entities/pos_product.dart';
import '../../providers/pos_providers.dart';
import '../controllers/pos_controller.dart';

class PosPage extends ConsumerWidget {
  const PosPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final barcodeService = ref.watch(barcodeScannerServiceProvider);
    ref.listen(barcodeScansProvider, (previous, next) {
      next.whenData((barcode) {
        ref.read(posSearchQueryProvider.notifier).update(barcode);
      });
    });

    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.f4): _CheckoutIntent(),
        SingleActivator(LogicalKeyboardKey.escape): _ClearCartIntent(),
      },
      child: Actions(
        actions: {
          _CheckoutIntent: CallbackAction<_CheckoutIntent>(
            onInvoke: (intent) {
              ref
                  .read(posCheckoutControllerProvider.notifier)
                  .processCheckout();
              return null;
            },
          ),
          _ClearCartIntent: CallbackAction<_ClearCartIntent>(
            onInvoke: (intent) {
              ref.read(posCartControllerProvider.notifier).clearCart();
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          onKeyEvent: (node, event) {
            barcodeService.handleKeyEvent(event);
            return KeyEventResult.ignored;
          },
          child: const _PosContent(),
        ),
      ),
    );
  }
}

class _PosContent extends ConsumerWidget {
  const _PosContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(posCartControllerProvider);

    return AdaptiveLayoutBuilder(
      builder: (context, breakpoint) {
        if (breakpoint.isMobile) {
          return CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: _ProductSearchPanel()),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
              const SliverToBoxAdapter(child: _ProductGridPanel()),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
              SliverToBoxAdapter(child: _CartPanel(cart: cart)),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
              flex: 7,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _ProductSearchPanel()),
                  SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
                  SliverToBoxAdapter(child: _ProductGridPanel()),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            SizedBox(
              width: breakpoint.isTablet ? 340 : 390,
              child: _CartPanel(cart: cart),
            ),
          ],
        );
      },
    );
  }
}

class _ProductSearchPanel extends ConsumerWidget {
  const _ProductSearchPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppSection(
      title: 'نقطة البيع',
      subtitle: 'بحث سريع جاهز للباركود ولوحة المفاتيح.',
      child: AppSearchField(
        hintText: 'ابحث باسم المنتج أو الباركود أو SKU',
        onChanged: (value) {
          ref.read(posSearchQueryProvider.notifier).update(value);
        },
      ),
    );
  }
}

class _ProductGridPanel extends ConsumerWidget {
  const _ProductGridPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(posProductsProvider);

    return products.when(
      data: (items) {
        if (items.isEmpty) {
          return const AppCard(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: SizedBox(
              height: 280,
              child: EmptyStateView(
                title: 'لا توجد منتجات جاهزة للبيع',
                message:
                    'سيظهر كتالوج نقطة البيع بعد إضافة المنتجات وربط المخزون.',
                icon: AppIcons.inventory,
              ),
            ),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 920
                ? 4
                : constraints.maxWidth > 640
                ? 3
                : 2;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                mainAxisExtent: 160,
              ),
              itemBuilder: (context, index) {
                return _ProductTile(product: items[index]);
              },
            );
          },
        );
      },
      error: (error, stackTrace) => const AppCard(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: SizedBox(
          height: 280,
          child: ErrorStateView(
            title: 'تعذر تحميل المنتجات',
            message: 'تحقق من الاتصال وصلاحيات المتجر.',
          ),
        ),
      ),
      loading: () => const AppCard(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: SizedBox(height: 280, child: LoadingView()),
      ),
    );
  }
}

class _ProductTile extends ConsumerWidget {
  const _ProductTile({required this.product});

  final PosProduct product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyFormatterProvider);
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      onTap: () =>
          ref.read(posCartControllerProvider.notifier).addProduct(product),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  product.name,
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(AppIcons.pos, color: colors.primary, size: 20),
            ],
          ),
          const Spacer(),
          Text(
            money.formatMinor(product.salePriceMinor),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            product.trackStock
                ? 'المتاح: ${product.quantityOnHand.toStringAsFixed(2)} ${product.unitName}'
                : 'غير مرتبط بالمخزون',
            style: Theme.of(context).textTheme.bodySmall,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _CartPanel extends ConsumerWidget {
  const _CartPanel({required this.cart});

  final PosCart cart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CartHeader(cart: cart),
          const SizedBox(height: AppSpacing.md),
          if (cart.items.isEmpty)
            const SizedBox(
              height: 220,
              child: EmptyStateView(
                title: 'السلة فارغة',
                message: 'اضغط على منتج لإضافته إلى الفاتورة.',
                icon: AppIcons.pos,
              ),
            )
          else ...[
            for (final item in cart.items) ...[
              _CartItemRow(item: item),
              const Divider(height: AppSpacing.lg),
            ],
            _DiscountControls(cart: cart),
            const SizedBox(height: AppSpacing.md),
            _PaymentMethodSelector(cart: cart),
            const SizedBox(height: AppSpacing.md),
            _CheckoutSummary(cart: cart),
          ],
        ],
      ),
    );
  }
}

class _CartHeader extends ConsumerWidget {
  const _CartHeader({required this.cart});

  final PosCart cart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(
          child: Text('السلة', style: Theme.of(context).textTheme.titleLarge),
        ),
        AppButton(
          label: 'تعليق',
          icon: Icons.pause_circle_outline,
          variant: AppButtonVariant.subtle,
          onPressed: cart.isEmpty
              ? null
              : () async {
                  final store = ref
                      .read(currentStoreProvider)
                      .when(
                        data: (store) => store,
                        error: (error, stackTrace) => null,
                        loading: () => null,
                      );
                  if (store == null) {
                    return;
                  }

                  final result = await ref
                      .read(suspendSaleProvider)
                      .call(storeId: store.id, cart: cart);
                  result.when(
                    success: (id) {
                      ref
                          .read(eventBusProvider)
                          .publish(
                            'SaleSuspended',
                            payload: {
                              'suspended_sale_id': id,
                              'store_id': store.id,
                            },
                          );
                      ref.read(posCartControllerProvider.notifier).clearCart();
                    },
                    failure: (failure) {
                      ref
                          .read(eventBusProvider)
                          .publish(
                            'SaleSuspendedFailed',
                            payload: {'message': failure.message},
                          );
                    },
                  );
                },
        ),
        const SizedBox(width: AppSpacing.xs),
        AppButton(
          label: 'مسح',
          icon: Icons.delete_outline,
          variant: AppButtonVariant.secondary,
          onPressed: cart.isEmpty
              ? null
              : () => ref.read(posCartControllerProvider.notifier).clearCart(),
        ),
      ],
    );
  }
}

class _CartItemRow extends ConsumerWidget {
  const _CartItemRow({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyFormatterProvider);
    final controller = ref.read(posCartControllerProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                item.product.name,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            IconButton(
              tooltip: 'حذف',
              onPressed: () => controller.removeProduct(item.product.id),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            _QuantityControls(item: item),
            const Spacer(),
            Text(
              money.formatMinor(item.lineTotalMinor),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ],
        ),
      ],
    );
  }
}

class _QuantityControls extends ConsumerWidget {
  const _QuantityControls({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(posCartControllerProvider.notifier);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          tooltip: 'تقليل',
          onPressed: () =>
              controller.updateQuantity(item.product.id, item.quantity - 1),
          icon: const Icon(Icons.remove),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Text(
            item.quantity.toStringAsFixed(item.quantity % 1 == 0 ? 0 : 2),
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'زيادة',
          onPressed: () =>
              controller.updateQuantity(item.product.id, item.quantity + 1),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

class _DiscountControls extends ConsumerWidget {
  const _DiscountControls({required this.cart});

  final PosCart cart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppSection(
      title: 'الخصم',
      child: Row(
        children: [
          Expanded(
            child: Text(
              'خصم على إجمالي الفاتورة',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          SizedBox(
            width: 118,
            child: TextField(
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(hintText: '0.00'),
              onSubmitted: (value) {
                ref
                    .read(posCartControllerProvider.notifier)
                    .applyCartDiscount(_parseMoneyToMinor(value));
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodSelector extends ConsumerStatefulWidget {
  const _PaymentMethodSelector({required this.cart});

  final PosCart cart;

  @override
  ConsumerState<_PaymentMethodSelector> createState() =>
      _PaymentMethodSelectorState();
}

class _PaymentMethodSelectorState
    extends ConsumerState<_PaymentMethodSelector> {
  PaymentMethod _method = PaymentMethod.cash;
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dueMinor = widget.cart.dueMinor;
    final money = ref.watch(moneyFormatterProvider);

    return AppSection(
      title: 'الدفع',
      subtitle: 'يدعم الدفع الجزئي والمختلط والآجل.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final method in PaymentMethod.values)
                ChoiceChip(
                  label: Text(method.labelAr),
                  selected: _method == method,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _method = method);
                    }
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: money.formatMinor(dueMinor),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppButton(
                label: 'إضافة',
                onPressed: dueMinor <= 0
                    ? null
                    : () {
                        final entered = _parseMoneyToMinor(
                          _amountController.text,
                        );
                        final amount = entered == 0 ? dueMinor : entered;
                        ref
                            .read(posCartControllerProvider.notifier)
                            .setPayment(_method, amount);
                        _amountController.clear();
                      },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CheckoutSummary extends ConsumerWidget {
  const _CheckoutSummary({required this.cart});

  final PosCart cart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyFormatterProvider);
    final checkout = ref.watch(posCheckoutControllerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SummaryRow(
          label: 'الإجمالي الفرعي',
          value: money.formatMinor(cart.subtotalMinor),
        ),
        _SummaryRow(
          label: 'الخصومات',
          value: money.formatMinor(cart.totalDiscountMinor),
        ),
        _SummaryRow(label: 'المدفوع', value: money.formatMinor(cart.paidMinor)),
        _SummaryRow(
          label: 'المتبقي',
          value: money.formatMinor(cart.dueMinor),
          emphasized: true,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'الربح المتوقع: ${money.formatMinor(cart.profitMinor)}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: 'إتمام البيع',
          icon: Icons.check_circle_outline,
          fullWidth: true,
          isLoading: checkout.isLoading,
          onPressed: cart.isEmpty
              ? null
              : () => ref
                    .read(posCheckoutControllerProvider.notifier)
                    .processCheckout(),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final style = emphasized
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}

int _parseMoneyToMinor(String value) {
  final normalized = value.trim().replaceAll(',', '.');
  final parsed = double.tryParse(normalized);
  if (parsed == null || parsed <= 0) {
    return 0;
  }

  return (parsed * 100).round();
}

final class _CheckoutIntent extends Intent {
  const _CheckoutIntent();
}

final class _ClearCartIntent extends Intent {
  const _ClearCartIntent();
}
