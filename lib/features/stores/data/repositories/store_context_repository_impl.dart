import '../../../../core/error/result.dart';
import '../../../../services/supabase/supabase_exception_mapper.dart';
import '../../domain/entities/store_entity.dart';
import '../../domain/repositories/store_context_repository.dart';
import '../datasources/store_remote_data_source.dart';

final class StoreContextRepositoryImpl implements StoreContextRepository {
  const StoreContextRepositoryImpl(this._remoteDataSource);

  final StoreRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<StoreEntity>>> fetchCurrentUserStores() async {
    try {
      final stores = await _remoteDataSource.fetchCurrentUserStores();
      return Success(stores.map((store) => store.toDomain()).toList());
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر تحميل المتاجر المتاحة.',
        ),
      );
    }
  }
}
