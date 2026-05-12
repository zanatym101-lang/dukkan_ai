import '../../../../services/supabase/supabase_service.dart';
import '../../domain/entities/checkout_request.dart';
import '../dtos/checkout_request_dto.dart';
import '../dtos/pos_product_dto.dart';

final class PosRemoteDataSource {
  const PosRemoteDataSource(this._supabase);

  final SupabaseService _supabase;

  Future<List<PosProductDto>> searchProducts({
    required String storeId,
    required String query,
    int limit = 40,
  }) async {
    final client = _supabase.client;
    if (client == null) {
      return const [];
    }

    const selectColumns =
        'id, sku, barcode, name_ar, unit_name, sale_price, cost_price, track_stock, product_stock_balances(quantity_on_hand)';
    final sanitizedQuery = query.trim();

    final List<Map<String, dynamic>> response = sanitizedQuery.isEmpty
        ? await client
              .from('products')
              .select(selectColumns)
              .eq('store_id', storeId)
              .eq('is_active', true)
              .order('name_ar')
              .limit(limit)
        : await client
              .from('products')
              .select(selectColumns)
              .eq('store_id', storeId)
              .eq('is_active', true)
              .or(
                'name_ar.ilike.%$sanitizedQuery%,barcode.eq.$sanitizedQuery,sku.ilike.%$sanitizedQuery%',
              )
              .limit(limit);

    return response
        .map((row) => PosProductDto.fromJson(Map<String, Object?>.from(row)))
        .toList(growable: false);
  }

  Future<String> processSale(CheckoutRequest request) async {
    final response = await _supabase.requireClient().rpc<String>(
      'process_pos_sale',
      params: CheckoutRequestDto(request).toRpcParams(),
    );

    return response;
  }

  Future<String> suspendSale({
    required String storeId,
    required Map<String, dynamic> cartSnapshot,
    String? customerId,
    String? note,
  }) async {
    final response = await _supabase.requireClient().rpc<String>(
      'suspend_pos_sale',
      params: {
        'p_store_id': storeId,
        'p_cart_snapshot': cartSnapshot,
        'p_customer_id': customerId,
        'p_note': note,
      },
    );

    return response;
  }
}
