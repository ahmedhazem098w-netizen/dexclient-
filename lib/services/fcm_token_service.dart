import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_constants.dart';

class FcmTokenService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// حفظ/تحديث FCM token في Supabase.
  /// يتم عبر RPC أمني حتى لا يبقى نفس token فعالاً لمستخدم سابق.
  Future<void> saveToken(String token) async {
    if (_supabase.auth.currentUser == null) return;

    final platform = Platform.isIOS ? 'ios' : 'android';
    await _supabase.rpc(AppConstants.rpcClaimFcmToken, params: {
      'p_token': token,
      'p_platform': platform,
    });
  }

  /// حذف token محدد (عند تسجيل الخروج)
  Future<void> deleteToken(String token) async {
    if (_supabase.auth.currentUser == null) return;

    await _supabase.rpc(AppConstants.rpcReleaseFcmToken, params: {
      'p_token': token,
    });
  }
}
