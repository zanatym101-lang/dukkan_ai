import '../../../../core/error/result.dart';
import '../../../../services/supabase/supabase_exception_mapper.dart';
import '../../domain/entities/inventory_intelligence.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../datasources/inventory_remote_data_source.dart';

final class InventoryRepositoryImpl implements InventoryRepository {
  const InventoryRepositoryImpl(this._remoteDataSource);

  final InventoryRemoteDataSource _remoteDataSource;

  @override
  Future<Result<InventoryIntelligenceSnapshot>> loadSnapshot(
    String storeId,
  ) async {
    try {
      return Success(await _remoteDataSource.loadSnapshot(storeId));
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر تحميل بيانات المخزون.',
        ),
      );
    }
  }

  @override
  Future<Result<String>> applyAdjustment({
    required String storeId,
    required String productId,
    required double quantityDelta,
    required String reason,
  }) async {
    try {
      return Success(
        await _remoteDataSource.applyAdjustment(
          storeId: storeId,
          productId: productId,
          quantityDelta: quantityDelta,
          reason: reason,
        ),
      );
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر تسجيل تسوية المخزون.',
        ),
      );
    }
  }

  @override
  Future<Result<String>> createCountSession({
    required String storeId,
    required String title,
  }) async {
    try {
      return Success(
        await _remoteDataSource.createCountSession(
          storeId: storeId,
          title: title,
        ),
      );
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر إنشاء جرد جديد.',
        ),
      );
    }
  }
}
