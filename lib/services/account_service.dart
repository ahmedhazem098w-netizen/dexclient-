import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_constants.dart';
import '../models/client_account_model.dart';

class AccountService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Fetch client accounts using the summary view (includes package details)
  Future<List<ClientAccountModel>> getMyAccounts(String clientId) async {
    try {
      final data = await _supabase
          .from(AppConstants.viewClientAccountSummary)
          .select('*')
          .eq('client_id', clientId)
          .order('created_at', ascending: false);

      return (data as List)
          .map((e) => ClientAccountModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Fallback: raw join with packages table
      final data = await _supabase
          .from(AppConstants.tableClientAccounts)
          .select(
            '*, '
            'package:packages(id, name, name_ar, price, duration_days, description, description_ar)',
          )
          .eq('client_id', clientId)
          .order('created_at', ascending: false);

      return (data as List).map((e) {
        final map = Map<String, dynamic>.from(e as Map);
        final pkg = map['package'] as Map<String, dynamic>?;
        if (pkg != null) {
          map['package_id'] ??= pkg['id'];
          map['package_name'] ??= pkg['name'];
          map['package_name_ar'] ??= pkg['name_ar'];
          map['package_price'] ??= pkg['price'];
          map['package_duration_days'] ??= pkg['duration_days'];
          map['package_description'] ??= pkg['description'];
          map['package_description_ar'] ??= pkg['description_ar'];
        }
        map.remove('package');
        return ClientAccountModel.fromJson(map);
      }).toList();
    }
  }
}
