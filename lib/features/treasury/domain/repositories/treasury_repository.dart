import '../../../../core/error/result.dart';
import '../entities/cashier_session.dart';

abstract interface class TreasuryRepository {
  Future<Result<TreasuryClosingSnapshot>> loadClosingSnapshot(String storeId);

  Future<Result<String>> openSession({
    required String storeId,
    required int openingCashMinor,
  });

  Future<Result<String>> closeSession({
    required String sessionId,
    required int actualCashMinor,
    String? notes,
  });
}
