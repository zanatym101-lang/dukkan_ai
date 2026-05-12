import '../../../../services/supabase/supabase_service.dart';
import '../../domain/entities/cashier_session.dart';

final class TreasuryRemoteDataSource {
  const TreasuryRemoteDataSource(this._supabase);

  final SupabaseService _supabase;

  Future<TreasuryClosingSnapshot> loadClosingSnapshot(String storeId) async {
    final client = _supabase.client;
    if (client == null) {
      return const TreasuryClosingSnapshot.empty();
    }

    final since = DateTime.now().toUtc().copyWith(
      hour: 0,
      minute: 0,
      second: 0,
      millisecond: 0,
      microsecond: 0,
    );

    final sessionRows = await client
        .from('cashier_sessions')
        .select(
          'id, status, opening_cash_amount, expected_cash_amount, actual_cash_amount, discrepancy_amount, opened_at, closed_at, closing_notes',
        )
        .eq('store_id', storeId)
        .order('opened_at', ascending: false)
        .limit(20);

    final inflowRows = await client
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

    return TreasuryClosingSnapshot(
      sessions: sessionRows
          .map(
            (Map<String, dynamic> row) => CashierSession(
              id: row['id'] as String,
              status: row['status'] as String,
              openingCashMinor: _numericToMinor(row['opening_cash_amount']),
              expectedCashMinor: _numericToMinor(row['expected_cash_amount']),
              actualCashMinor: row['actual_cash_amount'] == null
                  ? null
                  : _numericToMinor(row['actual_cash_amount']),
              discrepancyMinor: _numericToMinor(row['discrepancy_amount']),
              openedAt: DateTime.parse(row['opened_at'] as String).toUtc(),
              closedAt: row['closed_at'] == null
                  ? null
                  : DateTime.parse(row['closed_at'] as String).toUtc(),
              closingNotes: row['closing_notes'] as String?,
            ),
          )
          .toList(growable: false),
      todayInflowMinor: inflowRows.fold(
        0,
        (sum, row) => sum + _numericToMinor(row['amount']),
      ),
      todayExpenseMinor: expenseRows.fold(
        0,
        (sum, row) => sum + _numericToMinor(row['amount']),
      ),
    );
  }

  Future<String> openSession({
    required String storeId,
    required int openingCashMinor,
  }) {
    return _supabase.requireClient().rpc<String>(
      'open_cashier_session',
      params: {
        'p_store_id': storeId,
        'p_opening_cash_amount': openingCashMinor / 100,
      },
    );
  }

  Future<String> closeSession({
    required String sessionId,
    required int actualCashMinor,
    String? notes,
  }) {
    return _supabase.requireClient().rpc<String>(
      'close_cashier_session',
      params: {
        'p_session_id': sessionId,
        'p_actual_cash_amount': actualCashMinor / 100,
        'p_closing_notes': notes,
      },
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
