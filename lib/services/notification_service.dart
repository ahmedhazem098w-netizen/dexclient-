import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_constants.dart';
import '../models/notification_model.dart';

class NotificationService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// جلب الإشعارات مع pagination
  Future<List<NotificationModel>> getNotifications(
    String userId, {
    int page = 1,
    int pageSize = AppConstants.notificationsPageSize,
  }) async {
    final from = (page - 1) * pageSize;
    final to = from + pageSize - 1;
    final data = await _supabase
        .from(AppConstants.tableNotifications)
        .select('*')
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .range(from, to);
    return data.map((e) => NotificationModel.fromJson(e)).toList();
  }

  /// عدد الإشعارات غير المقروءة
  Future<int> getUnreadCount(String userId) async {
    final result = await _supabase
        .from(AppConstants.tableNotifications)
        .select('id')
        .eq('user_id', userId)
        .eq('is_read', false);
    return result.length;
  }

  /// تحديد إشعار واحد كمقروء
  Future<void> markAsRead(String notificationId) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    await _supabase
        .from(AppConstants.tableNotifications)
        .update({'is_read': true})
        .eq('id', notificationId)
        .eq('user_id', userId);
  }

  /// تحديد كل الإشعارات كمقروءة
  Future<void> markAllAsRead(String _) async {
    final currentUserId = _supabase.auth.currentUser?.id;
    if (currentUserId == null) return;

    await _supabase
        .from(AppConstants.tableNotifications)
        .update({'is_read': true})
        .eq('user_id', currentUserId)
        .eq('is_read', false);
  }

  /// حذف إشعار
  Future<void> deleteNotification(String notificationId) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    await _supabase
        .from(AppConstants.tableNotifications)
        .delete()
        .eq('id', notificationId)
        .eq('user_id', userId);
  }
}
