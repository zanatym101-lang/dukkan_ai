import '../../../../services/supabase/supabase_service.dart';
import '../../domain/entities/dashboard_snapshot.dart';

final class DashboardRemoteDataSource {
  const DashboardRemoteDataSource(this._supabase);

  final SupabaseService _supabase;

  Future<DashboardSnapshot> loadSnapshot(String storeId) async {
    final client = _supabase.client;
    if (client == null) {
      return const DashboardSnapshot.empty();
    }

    final since = DateTime.now().toUtc().copyWith(
      hour: 0,
      minute: 0,
      second: 0,
      millisecond: 0,
      microsecond: 0,
    );

    final salesRows = await client
        .from('sales')
        .select(
          'id, total_amount, paid_amount, due_amount, profit_amount, completed_at',
        )
        .eq('store_id', storeId)
        .gte('completed_at', since.toIso8601String())
        .order('completed_at', ascending: false)
        .limit(8);

    final treasuryRows = await client
        .from('treasury_transactions')
        .select('amount')
        .eq('store_id', storeId)
        .eq('direction', 'in')
        .gte('created_at', since.toIso8601String());

    final expenseRows = await client
        .from('treasury_transactions')
        .select('amount')
        .eq('store_id', storeId)
        .eq('direction', 'out')
        .gte('created_at', since.toIso8601String());

    final sessionRows = await client
        .from('cashier_sessions')
        .select('id, status, discrepancy_amount')
        .eq('store_id', storeId)
        .gte('opened_at', since.toIso8601String());

    final lowStockRows = await client
        .from('product_stock_balances')
        .select(
          'product_id, quantity_on_hand, products!inner(name_ar, reorder_point)',
        )
        .eq('store_id', storeId)
        .limit(8);

    final insightRows = await client
        .from('ai_insights')
        .select('id, category, severity, title, message, generated_at')
        .eq('store_id', storeId)
        .eq('status', 'open')
        .order('generated_at', ascending: false)
        .limit(6);

    final summaryRows = await client
        .from('daily_business_summaries')
        .select(
          'business_date, total_sales_amount, total_profit_amount, treasury_inflow_amount, expense_amount, low_stock_count, discrepancy_count',
        )
        .eq('store_id', storeId)
        .order('business_date', ascending: false)
        .limit(1);

    final recentSales = salesRows
        .map(
          (Map<String, dynamic> row) => RecentSaleSummary(
            id: row['id'] as String,
            totalMinor: _numericToMinor(row['total_amount']),
            paidMinor: _numericToMinor(row['paid_amount']),
            dueMinor: _numericToMinor(row['due_amount']),
            completedAt: DateTime.parse(row['completed_at'] as String).toUtc(),
          ),
        )
        .toList(growable: false);

    final lowStockProducts = lowStockRows
        .map((Map<String, dynamic> row) {
          final product = row['products'] as Map<String, dynamic>;
          return LowStockProductSummary(
            productId: row['product_id'] as String,
            name: product['name_ar'] as String,
            quantityOnHand: _numericToDouble(row['quantity_on_hand']),
            reorderPoint: _numericToDouble(product['reorder_point']),
          );
        })
        .where((product) => product.quantityOnHand <= product.reorderPoint)
        .toList(growable: false);

    return DashboardSnapshot(
      todaySalesMinor: recentSales.fold(
        0,
        (sum, sale) => sum + sale.totalMinor,
      ),
      todayProfitMinor: salesRows.fold(
        0,
        (sum, row) => sum + _numericToMinor(row['profit_amount']),
      ),
      treasuryInflowMinor: treasuryRows.fold(
        0,
        (sum, row) => sum + _numericToMinor(row['amount']),
      ),
      expenseMinor: expenseRows.fold(
        0,
        (sum, row) => sum + _numericToMinor(row['amount']),
      ),
      lowStockCount: lowStockProducts.length,
      cashierOpenCount: sessionRows
          .where((row) => row['status'] == 'open')
          .length,
      cashierDiscrepancyCount: sessionRows
          .where((row) => _numericToMinor(row['discrepancy_amount']) != 0)
          .length,
      recentSales: recentSales,
      lowStockProducts: lowStockProducts,
      aiInsights: insightRows
          .map(
            (Map<String, dynamic> row) => AiInsightSummary(
              id: row['id'] as String,
              category: row['category'] as String,
              severity: row['severity'] as String,
              title: row['title'] as String,
              message: row['message'] as String,
              generatedAt: DateTime.parse(
                row['generated_at'] as String,
              ).toUtc(),
            ),
          )
          .toList(growable: false),
      dailySummary: summaryRows.isEmpty
          ? null
          : DailyBusinessSummary(
              businessDate: DateTime.parse(
                summaryRows.first['business_date'] as String,
              ),
              totalSalesMinor: _numericToMinor(
                summaryRows.first['total_sales_amount'],
              ),
              totalProfitMinor: _numericToMinor(
                summaryRows.first['total_profit_amount'],
              ),
              treasuryInflowMinor: _numericToMinor(
                summaryRows.first['treasury_inflow_amount'],
              ),
              expenseMinor: _numericToMinor(
                summaryRows.first['expense_amount'],
              ),
              lowStockCount: summaryRows.first['low_stock_count'] as int? ?? 0,
              discrepancyCount:
                  summaryRows.first['discrepancy_count'] as int? ?? 0,
            ),
    );
  }

  Future<int> generateInsights(String storeId) async {
    return _supabase.requireClient().rpc<int>(
      'generate_operational_insights',
      params: {'p_store_id': storeId},
    );
  }

  Future<String> generateDailySummary(String storeId) async {
    return _supabase.requireClient().rpc<String>(
      'generate_daily_business_summary',
      params: {'p_store_id': storeId},
    );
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
