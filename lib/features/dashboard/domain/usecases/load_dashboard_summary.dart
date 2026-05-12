import '../../../../core/error/result.dart';
import '../entities/dashboard_snapshot.dart';
import '../repositories/dashboard_repository.dart';

final class LoadDashboardSummary {
  const LoadDashboardSummary(this._repository);

  final DashboardRepository _repository;

  Future<Result<DashboardSnapshot>> call(String storeId) {
    return _repository.loadSnapshot(storeId);
  }
}
