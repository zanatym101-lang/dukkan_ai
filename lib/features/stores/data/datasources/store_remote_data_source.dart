import '../../../../services/supabase/supabase_service.dart';
import '../dtos/store_dto.dart';

final class StoreRemoteDataSource {
  const StoreRemoteDataSource(this._supabase);

  final SupabaseService _supabase;

  Future<List<StoreDto>> fetchCurrentUserStores() async {
    final response = await _supabase
        .requireClient()
        .from('stores')
        .select(
          'id, name, country_code, currency_code, status, created_at, updated_at',
        )
        .eq('status', 'active')
        .order('name');

    return response
        .map((row) => StoreDto.fromJson(Map<String, Object?>.from(row)))
        .toList(growable: false);
  }
}
