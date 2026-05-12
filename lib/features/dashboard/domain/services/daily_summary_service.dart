import '../../../../core/error/result.dart';
import '../repositories/dashboard_repository.dart';

final class DailySummaryService {
  const DailySummaryService(this._repository);

  final DashboardRepository _repository;

  Future<Result<String>> generate(String storeId) {
    return _repository.generateDailySummary(storeId);
  }
}
