import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_constants.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

final notificationServiceProvider =
    Provider<NotificationService>((ref) => NotificationService());

/// عدد الإشعارات غير المقروءة — يُحدَّث عند التغيير
final unreadCountProvider = StateProvider<int>((ref) => 0);

/// آخر إشعار وصل عبر Realtime — لعرض الـ Banner
final pendingBannerProvider = StateProvider<NotificationModel?>((ref) => null);

/// Realtime subscription للإشعارات الجديدة
/// يُستدعى من AppScaffold بعد تأكيد Client Role
class RealtimeNotificationNotifier
    extends StateNotifier<List<NotificationModel>> {
  RealtimeNotificationNotifier(this._ref) : super([]);

  final Ref _ref;
  RealtimeChannel? _channel;
  int _reconnectAttempts = 0;
  int _generation = 0;

  void startListening(String userId) {
    final generation = ++_generation;
    _channel?.unsubscribe();
    _reconnectAttempts = 0;

    _channel = Supabase.instance.client
        .channel('${AppConstants.realtimeChannelPrefix}$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: AppConstants.tableNotifications,
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) {
            final newNotif = NotificationModel.fromJson(payload.newRecord);
            state = [newNotif, ...state];
            // تحديث عداد الإشعارات غير المقروءة
            _ref.read(unreadCountProvider.notifier).update((c) => c + 1);
            // تشغيل Banner
            _ref.read(pendingBannerProvider.notifier).state = newNotif;
          },
        )
        .subscribe((status, [error]) {
      if (status == RealtimeSubscribeStatus.closed &&
          _generation == generation &&
          _reconnectAttempts < AppConstants.reconnectMaxAttempts) {
        _reconnectAttempts++;
        Future.delayed(
          Duration(
              seconds:
                  _reconnectAttempts * AppConstants.reconnectBaseDelaySeconds),
          () {
            if (_generation == generation) startListening(userId);
          },
        );
      }
    });
  }

  void stopListening() {
    _generation++;
    _channel?.unsubscribe();
    _channel = null;
    _reconnectAttempts = 0;
  }

  @override
  void dispose() {
    stopListening();
    super.dispose();
  }
}

final realtimeNotificationProvider = StateNotifierProvider.autoDispose<
    RealtimeNotificationNotifier, List<NotificationModel>>((ref) {
  return RealtimeNotificationNotifier(ref);
});

// ── Paginated notifications list ──────────────────────────
final notificationsListProvider = FutureProvider.autoDispose
    .family<List<NotificationModel>, int>((ref, page) async {
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) return [];
  return ref
      .read(notificationServiceProvider)
      .getNotifications(userId, page: page);
});
