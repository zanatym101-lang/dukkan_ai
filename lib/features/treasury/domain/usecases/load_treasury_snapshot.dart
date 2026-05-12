import '../../../../core/error/result.dart';
import '../entities/cashier_session.dart';
import '../repositories/treasury_repository.dart';

final class LoadTreasurySnapshot {
  const LoadTreasurySnapshot(this._repository);

  final TreasuryRepository _repository;

  Future<Result<TreasuryClosingSnapshot>> call(String storeId) {
    return _repository.loadClosingSnapshot(storeId);
  }
}
