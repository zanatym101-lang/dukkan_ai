import '../../../../services/supabase/supabase_service.dart';
import '../../domain/entities/inventory_intelligence.dart';

final class InventoryRemoteDataSource {
  const InventoryRemoteDataSource(this._supabase);

  final SupabaseService _supabase;

  Future<InventoryIntelligenceSnapshot> loadSnapshot(String storeId) async {
    final client = _supabase.client;
    if (client == null) {
      return const InventoryIntelligenceSnapshot.empty();
    }

    final productRows = await client
        .from('products')
        .select(
          'id, name_ar, sale_price, cost_price, reorder_point, track_stock, product_stock_balances(quantity_on_hand)',
        )
        .eq('store_id', storeId)
        .eq('is_active', true)
        .order('name_ar')
        .limit(80);

    final movementRows = await client
        .from('stock_movements')
        .select(
          'id, quantity_delta, movement_type, reason, created_at, products!inner(name_ar)',
        )
        .eq('store_id', storeId)
        .order('created_at', ascending: false)
        .limit(30);

    final countRows = await client
        .from('inventory_counts')
        .select('id, title, status, started_at')
        .eq('store_id', storeId)
        .order('started_at', ascending: false)
        .limit(10);

    return InventoryIntelligenceSnapshot(
      products: productRows
          .map((Map<String, dynamic> row) {
            final stockRows = row['product_stock_balances'];
            final stock = stockRows is List<Object?> && stockRows.isNotEmpty
                ? stockRows.first as Map<String, dynamic>
                : const <String, dynamic>{};

            return InventoryProductSnapshot(
              productId: row['id'] as String,
              name: row['name_ar'] as String,
              quantityOnHand: _numericToDouble(stock['quantity_on_hand']),
              reorderPoint: _numericToDouble(row['reorder_point']),
              salePriceMinor: _numericToMinor(row['sale_price']),
              costPriceMinor: _numericToMinor(row['cost_price']),
              trackStock: row['track_stock'] as bool? ?? true,
            );
          })
          .toList(growable: false),
      movements: movementRows
          .map(
            (Map<String, dynamic> row) => StockMovementEntry(
              id: row['id'] as String,
              productName:
                  (row['products'] as Map<String, dynamic>)['name_ar']
                      as String,
              quantityDelta: _numericToDouble(row['quantity_delta']),
              movementType: row['movement_type'] as String,
              reason: row['reason'] as String?,
              createdAt: DateTime.parse(row['created_at'] as String).toUtc(),
            ),
          )
          .toList(growable: false),
      counts: countRows
          .map(
            (Map<String, dynamic> row) => InventoryCountSession(
              id: row['id'] as String,
              title: row['title'] as String,
              status: row['status'] as String,
              startedAt: DateTime.parse(row['started_at'] as String).toUtc(),
            ),
          )
          .toList(growable: false),
    );
  }

  Future<String> applyAdjustment({
    required String storeId,
    required String productId,
    required double quantityDelta,
    required String reason,
  }) async {
    return _supabase.requireClient().rpc<String>(
      'apply_inventory_adjustment',
      params: {
        'p_store_id': storeId,
        'p_product_id': productId,
        'p_quantity_delta': quantityDelta,
        'p_reason': reason,
      },
    );
  }

  Future<String> createCountSession({
    required String storeId,
    required String title,
  }) async {
    final row = await _supabase
        .requireClient()
        .from('inventory_counts')
        .insert({'store_id': storeId, 'title': title})
        .select('id')
        .single();

    return row['id'] as String;
  }

  static int _numericToMinor(Object? value) {
    return (_numericToDouble(value) * 100).round();
  }

  static double _numericToDouble(Object? value) {
    return switch (value) {
      final num numeric => numeric.toDouble(),
      final String text => double.tryParse(text) ?? 0,
      _ => 0,
    };
  }
}
