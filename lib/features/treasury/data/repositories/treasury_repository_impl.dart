import '../../../../core/error/result.dart';
import '../../../../services/supabase/supabase_exception_mapper.dart';
import '../../domain/entities/cashier_session.dart';
import '../../domain/repositories/treasury_repository.dart';
import '../datasources/treasury_remote_data_source.dart';

final class TreasuryRepositoryImpl implements TreasuryRepository {
  const TreasuryRepositoryImpl(this._remoteDataSource);

  final TreasuryRemoteDataSource _remoteDataSource;

  @override
  Future<Result<TreasuryClosingSnapshot>> loadClosingSnapshot(
    String storeId,
  ) async {
    try {
      return Success(await _remoteDataSource.loadClosingSnapshot(storeId));
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر تحميل إغلاق اليوم.',
        ),
      );
    }
  }

  @override
  Future<Result<String>> openSession({
    required String storeId,
    required int openingCashMinor,
  }) async {
    try {
      return Success(
        await _remoteDataSource.openSession(
          storeId: storeId,
          openingCashMinor: openingCashMinor,
        ),
      );
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر فتح الوردية.',
        ),
      );
    }
  }

  @override
  Future<Result<String>> closeSession({
    required String sessionId,
    required int actualCashMinor,
    String? notes,
  }) async {
    try {
      return Success(
        await _remoteDataSource.closeSession(
          sessionId: sessionId,
          actualCashMinor: actualCashMinor,
          notes: notes,
        ),
      );
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر إغلاق الوردية.',
        ),
      );
    }
  }
}
