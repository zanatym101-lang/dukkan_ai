import '../../../../core/error/result.dart';
import '../../../dashboard/domain/repositories/dashboard_repository.dart';

final class DeterministicInsightService {
  const DeterministicInsightService(this._repository);

  final DashboardRepository _repository;

  Future<Result<int>> generateForStore(String storeId) {
    return _repository.generateInsights(storeId);
  }
}
