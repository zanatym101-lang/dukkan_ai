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
import '../../../pos/providers/pos_providers.dart';
import '../../../stores/providers/store_context_providers.dart';
import '../../domain/entities/cashier_session.dart';
import '../../providers/treasury_providers.dart';

class TreasuryPage extends ConsumerWidget {
  const TreasuryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(treasuryClosingSnapshotProvider);

    return snapshot.when(
      data: (data) => _TreasuryContent(snapshot: data),
      error: (error, stackTrace) => const EmptyStateView(
        title: 'تعذر تحميل الخزينة',
        message: 'تحقق من الاتصال وصلاحيات المتجر.',
        icon: AppIcons.treasury,
      ),
      loading: () => const LoadingView(message: 'جار تحميل الخزينة'),
    );
  }
}

class _TreasuryContent extends ConsumerWidget {
  const _TreasuryContent({required this.snapshot});

  final TreasuryClosingSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyFormatterProvider);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'إغلاق اليوم',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              AppButton(
                label: snapshot.openSession == null
                    ? 'فتح وردية'
                    : 'إغلاق وردية',
                icon: snapshot.openSession == null
                    ? Icons.play_circle_outline
                    : Icons.stop_circle_outlined,
                onPressed: () {
                  final open = snapshot.openSession;
                  if (open == null) {
                    _openSession(context, ref);
                  } else {
                    _closeSession(context, ref, open);
                  }
                },
              ),
            ],
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        SliverToBoxAdapter(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final inflow = _MetricCard(
                title: 'تدفق نقدي اليوم',
                value: money.formatMinor(snapshot.todayInflowMinor),
                icon: Icons.south_west,
              );
              final expenses = _MetricCard(
                title: 'مصروفات اليوم',
                value: money.formatMinor(snapshot.todayExpenseMinor),
                icon: Icons.north_east,
              );

              if (constraints.maxWidth < 720) {
                return Column(
                  children: [
                    inflow,
                    const SizedBox(height: AppSpacing.md),
                    expenses,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: inflow),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: expenses),
                ],
              );
            },
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        SliverToBoxAdapter(
          child: _SessionsSection(sessions: snapshot.sessions),
        ),
      ],
    );
  }

  Future<void> _openSession(BuildContext context, WidgetRef ref) async {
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

    final openingController = TextEditingController();
    final confirmed = await AppDialog.show<bool>(
      context: context,
      title: 'فتح وردية',
      child: TextField(
        controller: openingController,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: 'رصيد البداية'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('فتح'),
        ),
      ],
    );
    if (confirmed != true) {
      return;
    }

    final result = await ref
        .read(treasuryRepositoryProvider)
        .openSession(
          storeId: store.id,
          openingCashMinor: _parseMoneyToMinor(openingController.text),
        );
    result.when(
      success: (id) {
        ref.invalidate(treasuryClosingSnapshotProvider);
        ref
            .read(eventBusProvider)
            .publish(
              'CashierSessionOpened',
              payload: {'cashier_session_id': id},
            );
      },
      failure: (failure) {},
    );
  }

  Future<void> _closeSession(
    BuildContext context,
    WidgetRef ref,
    CashierSession session,
  ) async {
    final actualController = TextEditingController();
    final notesController = TextEditingController();
    final confirmed = await AppDialog.show<bool>(
      context: context,
      title: 'إغلاق الوردية',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: actualController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'النقد الفعلي'),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: notesController,
            decoration: const InputDecoration(labelText: 'ملاحظات الإغلاق'),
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
          child: const Text('إغلاق'),
        ),
      ],
    );
    if (confirmed != true) {
      return;
    }

    final result = await ref
        .read(treasuryRepositoryProvider)
        .closeSession(
          sessionId: session.id,
          actualCashMinor: _parseMoneyToMinor(actualController.text),
          notes: notesController.text.trim(),
        );
    result.when(
      success: (id) {
        ref.invalidate(treasuryClosingSnapshotProvider);
        ref
            .read(eventBusProvider)
            .publish(
              'CashierSessionClosed',
              payload: {'cashier_session_id': id},
            );
      },
      failure: (failure) {},
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodySmall),
                Text(value, style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionsSection extends ConsumerWidget {
  const _SessionsSection({required this.sessions});

  final List<CashierSession> sessions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyFormatterProvider);

    return AppSection(
      title: 'ملخص الورديات',
      subtitle: 'المتوقع مقابل الفعلي مع كشف الفروقات.',
      child: AppCard(
        child: sessions.isEmpty
            ? const SizedBox(
                height: 220,
                child: EmptyStateView(
                  title: 'لا توجد ورديات',
                  message: 'افتح وردية لبدء تتبع النقد اليومي.',
                  icon: AppIcons.treasury,
                ),
              )
            : Column(
                children: [
                  for (final session in sessions)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        session.status == 'open'
                            ? 'وردية مفتوحة'
                            : 'وردية مغلقة',
                      ),
                      subtitle: Text(
                        'متوقع ${money.formatMinor(session.expectedCashMinor)} - فعلي ${session.actualCashMinor == null ? '-' : money.formatMinor(session.actualCashMinor!)}',
                      ),
                      trailing: Text(
                        money.formatMinor(session.discrepancyMinor),
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

int _parseMoneyToMinor(String value) {
  final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
  if (parsed == null || parsed < 0) {
    return 0;
  }
  return (parsed * 100).round();
}
