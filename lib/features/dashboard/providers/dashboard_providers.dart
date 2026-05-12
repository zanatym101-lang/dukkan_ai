import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/supabase/supabase_service.dart';
import '../../ai_assistant/domain/services/deterministic_insight_service.dart';
import '../../stores/providers/store_context_providers.dart';
import '../data/datasources/dashboard_remote_data_source.dart';
import '../data/repositories/dashboard_repository_impl.dart';
import '../domain/entities/dashboard_snapshot.dart';
import '../domain/repositories/dashboard_repository.dart';
import '../domain/services/daily_summary_service.dart';
import '../domain/usecases/load_dashboard_summary.dart';

final dashboardRemoteDataSourceProvider = Provider<DashboardRemoteDataSource>(
  (ref) => DashboardRemoteDataSource(ref.watch(supabaseServiceProvider)),
);

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepositoryImpl(ref.watch(dashboardRemoteDataSourceProvider));
});

final loadDashboardSummaryProvider = Provider<LoadDashboardSummary>((ref) {
  return LoadDashboardSummary(ref.watch(dashboardRepositoryProvider));
});

final deterministicInsightServiceProvider =
    Provider<DeterministicInsightService>(
      (ref) =>
          DeterministicInsightService(ref.watch(dashboardRepositoryProvider)),
    );

final dailySummaryServiceProvider = Provider<DailySummaryService>(
  (ref) => DailySummaryService(ref.watch(dashboardRepositoryProvider)),
);

final dashboardSnapshotProvider = FutureProvider<DashboardSnapshot>((
  ref,
) async {
  final store = ref
      .watch(currentStoreProvider)
      .when(
        data: (store) => store,
        error: (error, stackTrace) => null,
        loading: () => null,
      );
  if (store == null) {
    return const DashboardSnapshot.empty();
  }

  final result = await ref.watch(loadDashboardSummaryProvider).call(store.id);
  return result.when(
    success: (snapshot) => snapshot,
    failure: (failure) => throw failure,
  );
});
