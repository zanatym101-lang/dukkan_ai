import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design_system/foundations/app_icons.dart';
import '../../../../design_system/foundations/app_spacing.dart';
import '../../../../design_system/widgets/app_button.dart';
import '../../../../design_system/widgets/app_card.dart';
import '../../../../design_system/widgets/app_dialog.dart';
import '../../../../design_system/widgets/app_section.dart';
import '../../../../events/services/event_bus.dart';
import '../../../../shared/presentation/widgets/empty_state_view.dart';
import '../../../../shared/presentation/widgets/loading_view.dart';
import '../../../stores/providers/store_context_providers.dart';
import '../../domain/entities/inventory_intelligence.dart';
import '../../providers/inventory_providers.dart';

class InventoryPage extends ConsumerWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(inventorySnapshotProvider);

    return snapshot.when(
      data: (data) => _InventoryContent(snapshot: data),
      error: (error, stackTrace) => const EmptyStateView(
        title: 'تعذر تحميل المخزون',
        message: 'تحقق من الاتصال وصلاحيات المتجر.',
        icon: AppIcons.inventory,
      ),
      loading: () => const LoadingView(message: 'جار تحميل المخزون'),
    );
  }
}

class _InventoryContent extends ConsumerWidget {
  const _InventoryContent({required this.snapshot});

  final InventoryIntelligenceSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics = ref.watch(stockAnalyticsServiceProvider);
    final lowStock = analytics.detectLowStock(snapshot);
    final discrepancies = analytics.detectDiscrepancies(snapshot);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'ذكاء المخزون',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              AppButton(
                label: 'جرد جديد',
                icon: Icons.fact_check_outlined,
                variant: AppButtonVariant.secondary,
                onPressed: () => _createCountSession(context, ref),
              ),
            ],
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        SliverToBoxAdapter(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final products = _InventoryProductsSection(
                products: snapshot.products,
                lowStock: lowStock,
              );
              final alerts = _InventoryAlertsSection(
                lowStock: lowStock,
                discrepancies: discrepancies,
              );

              if (constraints.maxWidth < 900) {
                return Column(
                  children: [
                    products,
                    const SizedBox(height: AppSpacing.lg),
                    alerts,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: products),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(child: alerts),
                ],
              );
            },
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        SliverToBoxAdapter(
          child: _StockMovementTimeline(movements: snapshot.movements),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        SliverToBoxAdapter(
          child: _InventoryCountsSection(counts: snapshot.counts),
        ),
      ],
    );
  }

  Future<void> _createCountSession(BuildContext context, WidgetRef ref) async {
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

    final titleController = TextEditingController(text: 'جرد اليوم');
    final confirmed = await AppDialog.show<bool>(
      context: context,
      title: 'بدء جرد جديد',
      child: TextField(
        controller: titleController,
        decoration: const InputDecoration(labelText: 'اسم الجرد'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('بدء'),
        ),
      ],
    );

    if (confirmed != true) {
      return;
    }

    final result = await ref
        .read(inventoryRepositoryProvider)
        .createCountSession(
          storeId: store.id,
          title: titleController.text.trim().isEmpty
              ? 'جرد جديد'
              : titleController.text.trim(),
        );
    result.when(
      success: (id) {
        ref.invalidate(inventorySnapshotProvider);
        ref
            .read(eventBusProvider)
            .publish(
              'InventoryCountStarted',
              payload: {'inventory_count_id': id, 'store_id': store.id},
            );
      },
      failure: (failure) {},
    );
  }
}

class _InventoryProductsSection extends ConsumerWidget {
  const _InventoryProductsSection({
    required this.products,
    required this.lowStock,
  });

  final List<InventoryProductSnapshot> products;
  final List<InventoryProductSnapshot> lowStock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppSection(
      title: 'المنتجات',
      subtitle: '${products.length} منتج - منخفض: ${lowStock.length}',
      child: AppCard(
        child: products.isEmpty
            ? const SizedBox(
                height: 220,
                child: EmptyStateView(
                  title: 'لا توجد منتجات',
                  message: 'أضف المنتجات ليبدأ تحليل المخزون.',
                  icon: AppIcons.inventory,
                ),
              )
            : Column(
                children: [
                  for (final product in products.take(12))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(product.name),
                      subtitle: Text(
                        'المتاح ${product.quantityOnHand.toStringAsFixed(2)} - حد الطلب ${product.reorderPoint.toStringAsFixed(2)}',
                      ),
                      trailing: AppButton(
                        label: 'تسوية',
                        variant: AppButtonVariant.subtle,
                        onPressed: () =>
                            _showAdjustmentDialog(context, ref, product),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Future<void> _showAdjustmentDialog(
    BuildContext context,
    WidgetRef ref,
    InventoryProductSnapshot product,
  ) async {
    final quantityController = TextEditingController();
    final reasonController = TextEditingController();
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

    final confirmed = await AppDialog.show<bool>(
      context: context,
      title: 'تسوية ${product.name}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: quantityController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'فرق الكمية'),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: reasonController,
            decoration: const InputDecoration(labelText: 'سبب التسوية'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('تسجيل'),
        ),
      ],
    );

    if (confirmed != true) {
      return;
    }

    final delta = double.tryParse(quantityController.text.trim()) ?? 0;
    if (delta == 0) {
      return;
    }

    final result = await ref
        .read(inventoryRepositoryProvider)
        .applyAdjustment(
          storeId: store.id,
          productId: product.productId,
          quantityDelta: delta,
          reason: reasonController.text.trim().isEmpty
              ? 'تسوية يدوية'
              : reasonController.text.trim(),
        );
    result.when(
      success: (id) {
        ref.invalidate(inventorySnapshotProvider);
        ref
            .read(eventBusProvider)
            .publish(
              'InventoryAdjusted',
              payload: {'adjustment_id': id, 'product_id': product.productId},
            );
      },
      failure: (failure) {},
    );
  }
}

class _InventoryAlertsSection extends StatelessWidget {
  const _InventoryAlertsSection({
    required this.lowStock,
    required this.discrepancies,
  });

  final List<InventoryProductSnapshot> lowStock;
  final List<InventoryProductSnapshot> discrepancies;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'تنبيهات المخزون',
      subtitle: 'منخفض ومتناقض حسب الرصيد الدفتري.',
      child: AppCard(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.warning_amber_outlined),
              title: const Text('مخزون منخفض'),
              subtitle: Text('${lowStock.length} منتج يحتاج متابعة'),
            ),
            ListTile(
              leading: const Icon(Icons.difference_outlined),
              title: const Text('فروقات حرجة'),
              subtitle: Text('${discrepancies.length} منتج برصيد سالب'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StockMovementTimeline extends StatelessWidget {
  const _StockMovementTimeline({required this.movements});

  final List<StockMovementEntry> movements;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'حركة المخزون',
      subtitle: 'سجل غير قابل للتعديل من stock_movements.',
      child: AppCard(
        child: movements.isEmpty
            ? const SizedBox(
                height: 180,
                child: EmptyStateView(
                  title: 'لا توجد حركات',
                  message: 'ستظهر المبيعات والتسويات والمشتريات هنا.',
                ),
              )
            : Column(
                children: [
                  for (final movement in movements)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(movement.productName),
                      subtitle: Text(movement.reason ?? movement.movementType),
                      trailing: Text(movement.quantityDelta.toStringAsFixed(2)),
                    ),
                ],
              ),
      ),
    );
  }
}

class _InventoryCountsSection extends StatelessWidget {
  const _InventoryCountsSection({required this.counts});

  final List<InventoryCountSession> counts;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'جلسات الجرد',
      subtitle: 'أساس expected vs actual وتتبع الفروقات.',
      child: AppCard(
        child: counts.isEmpty
            ? const SizedBox(
                height: 160,
                child: EmptyStateView(
                  title: 'لا توجد جلسات جرد',
                  message: 'ابدأ جردا جديدا لمراجعة الفروقات.',
                ),
              )
            : Column(
                children: [
                  for (final count in counts)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(count.title),
                      subtitle: Text(count.status),
                      trailing: const Icon(Icons.fact_check_outlined),
                    ),
                ],
              ),
      ),
    );
  }
}
