import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_constants.dart';
import '../models/client_model.dart';

class ClientService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// التحقق من أن المستخدم الحالي هو Client وإرجاع clientId
  Future<String?> getClientId() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;
    final result = await _supabase
        .from(AppConstants.tableClients)
        .select('id')
        .eq('user_id', user.id)
        .maybeSingle();
    return result?['id'] as String?;
  }

  /// جلب بيانات العميل الكاملة
  Future<ClientModel?> getClientProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;
    final result = await _supabase
        .from(AppConstants.tableClients)
        .select('*')
        .eq('user_id', user.id)
        .maybeSingle();
    if (result == null) return null;
    return ClientModel.fromJson(result);
  }

  /// التحقق من أن العميل نشط — للتحقق الدوري من الصلاحية
  /// إذا رجع false → يجب تسجيل الخروج
  Future<bool> verifyClientActive() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return false;
    // جدول clients لا يحتوي على is_active حسب الـ schema
    // نتحقق فقط من وجود سجل بالـ user_id
    final result = await _supabase
        .from(AppConstants.tableClients)
        .select('id')
        .eq('user_id', user.id)
        .maybeSingle();
    return result != null;
  }
}
