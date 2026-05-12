import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design_system/foundations/app_icons.dart';
import '../../../../design_system/foundations/app_spacing.dart';
import '../../../../design_system/widgets/app_card.dart';
import '../../../../design_system/widgets/app_section.dart';
import '../../../../design_system/widgets/kpi_card.dart';
import '../../../../events/services/event_bus.dart';
import '../../../../shared/presentation/layout/responsive_breakpoints.dart';
import '../../../../shared/presentation/layout/responsive_layout.dart';
import '../../../../shared/presentation/widgets/loading_view.dart';
import '../../../pos/providers/pos_providers.dart';
import '../../../stores/providers/store_context_providers.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../providers/dashboard_providers.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(dashboardSnapshotProvider);

    return AdaptiveLayoutBuilder(
      builder: (context, breakpoint) {
        return snapshot.when(
          data: (data) =>
              _DashboardContent(snapshot: data, breakpoint: breakpoint),
          error: (error, stackTrace) => _DashboardContent(
            snapshot: const DashboardSnapshot.empty(),
            breakpoint: breakpoint,
          ),
          loading: () => const LoadingView(message: 'جار تحميل لوحة التحكم'),
        );
      },
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.snapshot, required this.breakpoint});

  final DashboardSnapshot snapshot;
  final ResponsiveBreakpoint breakpoint;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _DashboardHeader(breakpoint: breakpoint)),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        SliverToBoxAdapter(
          child: _KpiGrid(snapshot: snapshot, breakpoint: breakpoint),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        SliverToBoxAdapter(
          child: _DashboardSections(snapshot: snapshot, breakpoint: breakpoint),
        ),
      ],
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.breakpoint});

  final ResponsiveBreakpoint breakpoint;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'لوحة التحكم',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'نظرة تشغيلية سريعة على المتجر الحالي.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        if (!breakpoint.isMobile)
          const _SyncStatusPill(label: 'متصل ببيانات التشغيل عند توفرها'),
      ],
    );
  }
}

class _KpiGrid extends ConsumerWidget {
  const _KpiGrid({required this.snapshot, required this.breakpoint});

  final DashboardSnapshot snapshot;
  final ResponsiveBreakpoint breakpoint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyFormatterProvider);
    final items = [
      _KpiItem(
        'مبيعات اليوم',
        money.formatMinor(snapshot.todaySalesMinor),
        AppIcons.pos,
        KpiTrend.neutral,
      ),
      _KpiItem(
        'المخزون المنخفض',
        snapshot.lowStockCount.toString(),
        AppIcons.inventory,
        KpiTrend.warning,
      ),
      _KpiItem(
        'تدفق الخزينة',
        money.formatMinor(snapshot.treasuryInflowMinor),
        AppIcons.treasury,
        KpiTrend.success,
      ),
      const _KpiItem(
        'طلبات الشراء',
        'قيد الربط',
        AppIcons.purchases,
        KpiTrend.neutral,
      ),
    ];
    final columns = switch (breakpoint) {
      ResponsiveBreakpoint.mobile => 1,
      ResponsiveBreakpoint.tablet => 2,
      ResponsiveBreakpoint.desktop => 4,
      ResponsiveBreakpoint.wide => 4,
    };

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        mainAxisExtent: 154,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return KpiCard(
          title: item.title,
          value: item.value,
          icon: item.icon,
          trend: item.trend,
          caption: index == 3
              ? 'سيتم ربطها بوحدة المشتريات.'
              : 'قراءة من جداول البيع والخزينة والمخزون.',
        );
      },
    );
  }
}

class _DashboardSections extends StatelessWidget {
  const _DashboardSections({required this.snapshot, required this.breakpoint});

  final DashboardSnapshot snapshot;
  final ResponsiveBreakpoint breakpoint;

  @override
  Widget build(BuildContext context) {
    final primaryColumn = Column(
      children: [
        _RecentActivitySection(recentSales: snapshot.recentSales),
        const SizedBox(height: AppSpacing.lg),
        _LowStockSection(products: snapshot.lowStockProducts),
      ],
    );
    final secondaryColumn = Column(
      children: [
        _AiInsightsSection(insights: snapshot.aiInsights),
        const SizedBox(height: AppSpacing.lg),
        _TreasurySummarySection(snapshot: snapshot),
        const SizedBox(height: AppSpacing.lg),
        _CashierStatusSection(snapshot: snapshot),
      ],
    );

    if (breakpoint.isMobile) {
      return Column(
        children: [
          primaryColumn,
          const SizedBox(height: AppSpacing.lg),
          secondaryColumn,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: primaryColumn),
        const SizedBox(width: AppSpacing.lg),
        Expanded(flex: 2, child: secondaryColumn),
      ],
    );
  }
}

class _RecentActivitySection extends ConsumerWidget {
  const _RecentActivitySection({required this.recentSales});

  final List<RecentSaleSummary> recentSales;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyFormatterProvider);

    return AppSection(
      title: 'آخر المبيعات',
      subtitle: 'قراءة مباشرة من جدول sales.',
      child: AppCard(
        child: recentSales.isEmpty
            ? const _PlaceholderPanel(
                icon: Icons.timeline_outlined,
                title: 'لا توجد مبيعات بعد',
                message: 'ستظهر العمليات بعد أول بيع مكتمل من نقطة البيع.',
              )
            : Column(
                children: [
                  for (final sale in recentSales)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(money.formatMinor(sale.totalMinor)),
                      subtitle: Text(
                        'مدفوع ${money.formatMinor(sale.paidMinor)} - متبقي ${money.formatMinor(sale.dueMinor)}',
                      ),
                      trailing: const Icon(Icons.receipt_long_outlined),
                    ),
                ],
              ),
      ),
    );
  }
}

class _AiInsightsSection extends ConsumerWidget {
  const _AiInsightsSection({required this.insights});

  final List<AiInsightSummary> insights;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppSection(
      title: 'رؤى الذكاء الاصطناعي',
      subtitle: 'منطق حتمي مبني على السجلات الفعلية.',
      trailing: TextButton.icon(
        onPressed: () => _generateInsights(ref),
        icon: const Icon(AppIcons.aiAssistant),
        label: const Text('تحديث'),
      ),
      child: AppCard(
        child: insights.isEmpty
            ? const _PlaceholderPanel(
                icon: AppIcons.aiAssistant,
                title: 'لا توجد رؤى مفتوحة',
                message: 'اضغط تحديث لتوليد رؤى حتمية من المخزون والخزينة.',
              )
            : Column(
                children: [
                  for (final insight in insights)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        insight.severity == 'critical'
                            ? Icons.report_outlined
                            : Icons.lightbulb_outline,
                      ),
                      title: Text(insight.title),
                      subtitle: Text(insight.message),
                    ),
                ],
              ),
      ),
    );
  }

  Future<void> _generateInsights(WidgetRef ref) async {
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
        .read(deterministicInsightServiceProvider)
        .generateForStore(store.id);
    result.when(
      success: (count) {
        ref.invalidate(dashboardSnapshotProvider);
        ref
            .read(eventBusProvider)
            .publish(
              'AiInsightGenerated',
              payload: {'store_id': store.id, 'count': count},
            );
      },
      failure: (failure) {},
    );
  }
}

class _TreasurySummarySection extends ConsumerWidget {
  const _TreasurySummarySection({required this.snapshot});

  final DashboardSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyFormatterProvider);

    return AppSection(
      title: 'ملخص الخزينة',
      subtitle: 'تدفق مالي من دفتر treasury_transactions.',
      trailing: TextButton(
        onPressed: () => _generateSummary(ref),
        child: const Text('ملخص اليوم'),
      ),
      child: AppCard(
        child: Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('داخل الخزينة'),
              trailing: Text(money.formatMinor(snapshot.treasuryInflowMinor)),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('مصروفات'),
              trailing: Text(money.formatMinor(snapshot.expenseMinor)),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('ربح اليوم'),
              trailing: Text(money.formatMinor(snapshot.todayProfitMinor)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generateSummary(WidgetRef ref) async {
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
        .read(dailySummaryServiceProvider)
        .generate(store.id);
    result.when(
      success: (id) {
        ref.invalidate(dashboardSnapshotProvider);
        ref
            .read(eventBusProvider)
            .publish(
              'DailySummaryGenerated',
              payload: {'summary_id': id, 'store_id': store.id},
            );
      },
      failure: (failure) {},
    );
  }
}

class _CashierStatusSection extends StatelessWidget {
  const _CashierStatusSection({required this.snapshot});

  final DashboardSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'حالة الكاشير',
      subtitle: 'ورديات مفتوحة وفروقات نقدية.',
      child: AppCard(
        child: Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('ورديات مفتوحة'),
              trailing: Text(snapshot.cashierOpenCount.toString()),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('فروقات إغلاق'),
              trailing: Text(snapshot.cashierDiscrepancyCount.toString()),
            ),
          ],
        ),
      ),
    );
  }
}

class _LowStockSection extends StatelessWidget {
  const _LowStockSection({required this.products});

  final List<LowStockProductSummary> products;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'المخزون المنخفض',
      subtitle: 'قراءة من product_stock_balances.',
      child: AppCard(
        child: products.isEmpty
            ? const _PlaceholderPanel(
                icon: AppIcons.inventory,
                title: 'لا توجد تنبيهات مخزون',
                message: 'ستظهر المنتجات التي وصلت إلى حد إعادة الطلب.',
              )
            : Column(
                children: [
                  for (final product in products)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(product.name),
                      subtitle: Text(
                        'المتاح ${product.quantityOnHand.toStringAsFixed(2)} / حد الطلب ${product.reorderPoint.toStringAsFixed(2)}',
                      ),
                      trailing: const Icon(AppIcons.inventory),
                    ),
                ],
              ),
      ),
    );
  }
}

class _PlaceholderPanel extends StatelessWidget {
  const _PlaceholderPanel({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 170),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: colors.primary),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(message, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _SyncStatusPill extends StatelessWidget {
  const _SyncStatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(color: colors.primary),
      ),
    );
  }
}

final class _KpiItem {
  const _KpiItem(this.title, this.value, this.icon, this.trend);

  final String title;
  final String value;
  final IconData icon;
  final KpiTrend trend;
}
