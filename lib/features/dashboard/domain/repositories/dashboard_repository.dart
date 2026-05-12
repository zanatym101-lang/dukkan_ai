import '../../../../core/error/result.dart';
import '../entities/dashboard_snapshot.dart';

abstract interface class DashboardRepository {
  Future<Result<DashboardSnapshot>> loadSnapshot(String storeId);

  Future<Result<int>> generateInsights(String storeId);

  Future<Result<String>> generateDailySummary(String storeId);
}
