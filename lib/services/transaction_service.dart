import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_constants.dart';
import '../models/transaction_model.dart';

class TransactionService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Fetch transactions visible to the client (approved + visible_to_client)
  Future<List<TransactionModel>> getVisibleTransactions(
    String clientId, {
    String? accountId,
  }) async {
    // Financial data must fail closed. Never fall back to a broader query that
    // omits client visibility/approval filters if schema or RLS checks fail.
    var filterQuery = _supabase
        .from(AppConstants.tableTransactions)
        .select(
          'id, type, amount, description, category, transaction_date, '
          'created_at, visible_to_client, is_approved, payment_method, '
          'client_id, account_id:client_account_id',
        )
        .eq('client_id', clientId)
        .eq('visible_to_client', true)
        .eq('is_approved', true);

    if (accountId != null) {
      filterQuery = filterQuery.eq('client_account_id', accountId);
    }

    final data = await filterQuery.order('transaction_date', ascending: false);
    return (data as List)
        .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
