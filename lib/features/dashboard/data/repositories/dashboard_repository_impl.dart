import '../../../../core/error/result.dart';
import '../../../../services/supabase/supabase_exception_mapper.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_data_source.dart';

final class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl(this._remoteDataSource);

  final DashboardRemoteDataSource _remoteDataSource;

  @override
  Future<Result<DashboardSnapshot>> loadSnapshot(String storeId) async {
    try {
      return Success(await _remoteDataSource.loadSnapshot(storeId));
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر تحميل ملخص لوحة التحكم.',
        ),
      );
    }
  }

  @override
  Future<Result<int>> generateInsights(String storeId) async {
    try {
      return Success(await _remoteDataSource.generateInsights(storeId));
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر توليد الرؤى التشغيلية.',
        ),
      );
    }
  }

  @override
  Future<Result<String>> generateDailySummary(String storeId) async {
    try {
      return Success(await _remoteDataSource.generateDailySummary(storeId));
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر توليد ملخص اليوم.',
        ),
      );
    }
  }
}
