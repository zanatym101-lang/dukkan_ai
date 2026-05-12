import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/result.dart';
import '../../../services/supabase/supabase_exception_mapper.dart';
import '../../../services/supabase/supabase_service.dart';
import '../domain/entities/assistant_intent.dart';

final class AssistantRepository {
  const AssistantRepository(this._supabase);

  final SupabaseService _supabase;

  Future<Result<String>> answer({
    required String storeId,
    required String query,
    required AssistantIntent intent,
  }) async {
    try {
      final client = _supabase.client;
      if (client == null) {
        return const Success('اتصل بقاعدة البيانات لعرض إجابة تشغيلية دقيقة.');
      }

      final response = switch (intent) {
        AssistantIntent.salesSummary => await _salesSummary(client, storeId),
        AssistantIntent.profitSummary => await _profitSummary(client, storeId),
        AssistantIntent.lowStock => await _lowStock(client, storeId),
        AssistantIntent.customerDebts => await _customerDebts(client, storeId),
        AssistantIntent.treasuryBalances => await _treasury(client, storeId),
        AssistantIntent.topProducts => await _topProducts(client, storeId),
        AssistantIntent.suspiciousActivity => await _suspicious(
          client,
          storeId,
        ),
        AssistantIntent.unknown =>
          'لم أتعرف على الطلب. اسأل عن المبيعات أو الربح أو المخزون أو الخزينة.',
      };
      await _saveMessage(storeId, 'user', query, intent.name);
      await _saveMessage(storeId, 'assistant', response, intent.name);
      return Success(response);
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر تنفيذ سؤال المساعد.',
        ),
      );
    }
  }

  Future<String> _salesSummary(SupabaseClient client, String storeId) async {
    final rows = await _selectRows(
      client.from('sales').select('total_amount').eq('store_id', storeId),
    );
    final total = rows.fold<double>(
      0,
      (sum, row) => sum + _num(row['total_amount']),
    );
    return 'إجمالي المبيعات المسجل هو ${total.toStringAsFixed(2)}.';
  }

  Future<String> _profitSummary(SupabaseClient client, String storeId) async {
    final rows = await _selectRows(
      client.from('sales').select('profit_amount').eq('store_id', storeId),
    );
    final total = rows.fold<double>(
      0,
      (sum, row) => sum + _num(row['profit_amount']),
    );
    return 'إجمالي الربح المسجل هو ${total.toStringAsFixed(2)}.';
  }

  Future<String> _lowStock(SupabaseClient client, String storeId) async {
    final rows = await _selectRows(
      client
          .from('product_stock_balances')
          .select('quantity_on_hand, products!inner(name_ar, reorder_point)')
          .eq('store_id', storeId)
          .limit(10),
    );
    final low = rows.where((row) {
      final product = row['products'];
      if (product is! Map<String, dynamic>) {
        return false;
      }
      return _num(row['quantity_on_hand']) <= _num(product['reorder_point']);
    }).length;
    return 'عدد المنتجات منخفضة المخزون في العينة الحالية: $low.';
  }

  Future<String> _customerDebts(SupabaseClient client, String storeId) async {
    final rows = await _selectRows(
      client.from('customers').select('current_debt').eq('store_id', storeId),
    );
    final total = rows.fold<double>(
      0,
      (sum, row) => sum + _num(row['current_debt']),
    );
    return 'إجمالي ديون العملاء المسجلة هو ${total.toStringAsFixed(2)}.';
  }

  Future<String> _treasury(SupabaseClient client, String storeId) async {
    final rows = await _selectRows(
      client
          .from('treasury_transactions')
          .select('amount, direction')
          .eq('store_id', storeId),
    );
    final inflow = rows
        .where((row) => row['direction'] == 'in')
        .fold<double>(0, (sum, row) => sum + _num(row['amount']));
    return 'إجمالي التدفقات الداخلة للخزينة هو ${inflow.toStringAsFixed(2)}.';
  }

  Future<String> _topProducts(SupabaseClient client, String storeId) async {
    final rows = await _selectRows(
      client
          .from('sale_items')
          .select('product_name, quantity')
          .eq('store_id', storeId)
          .limit(50),
    );
    if (rows.isEmpty) {
      return 'لا توجد مبيعات منتجات كافية بعد.';
    }

    final quantitiesByProduct = <String, double>{};
    for (final row in rows) {
      final name = (row['product_name'] as String?) ?? 'منتج غير مسمى';
      quantitiesByProduct[name] =
          (quantitiesByProduct[name] ?? 0) + _num(row['quantity']);
    }
    final top = quantitiesByProduct.entries.toList()
      ..sort((left, right) => right.value.compareTo(left.value));

    return 'أعلى منتج في العينة الحالية: ${top.first.key} بكمية ${top.first.value.toStringAsFixed(2)}.';
  }

  Future<String> _suspicious(SupabaseClient client, String storeId) async {
    final rows = await _selectRows(
      client
          .from('cashier_sessions')
          .select('discrepancy_amount')
          .eq('store_id', storeId),
    );
    final count = rows
        .where((row) => _num(row['discrepancy_amount']) != 0)
        .length;
    return 'عدد فروقات الإغلاق المسجلة: $count.';
  }

  Future<void> _saveMessage(
    String storeId,
    String role,
    String content,
    String intent,
  ) async {
    final client = _supabase.client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) {
      return;
    }
    final conversation = await _selectOne(
      client
          .from('assistant_conversations')
          .insert({'store_id': storeId, 'profile_id': user.id})
          .select('id')
          .single(),
    );
    await client.from('assistant_messages').insert({
      'conversation_id': conversation['id'],
      'store_id': storeId,
      'role': role,
      'intent': intent,
      'content': content,
    });
  }

  Future<List<Map<String, dynamic>>> _selectRows(
    Future<Object?> request,
  ) async {
    final response = await request;
    if (response is List) {
      return response
          .whereType<Map<Object?, Object?>>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList(growable: false);
    }
    return const [];
  }

  Future<Map<String, dynamic>> _selectOne(Future<Object?> request) async {
    final response = await request;
    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }
    return const {};
  }

  double _num(Object? value) {
    return switch (value) {
      final num n => n.toDouble(),
      final String s => double.tryParse(s) ?? 0,
      _ => 0,
    };
  }
}
