import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../config/app_colors.dart';
import '../../models/notification_model.dart';
import '../../providers/notification_provider.dart';
import '../../services/notification_navigation_service.dart';
import '../../utils/app_date_formatter.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/notification/notification_type_icon.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  int _page = 1;
  final List<NotificationModel> _all = [];
  bool _hasMore = true;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadPage(1);
  }

  Future<void> _loadPage(int page) async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;
      final service = ref.read(notificationServiceProvider);
      final items = await service.getNotifications(userId, page: page);
      setState(() {
        if (page == 1) _all.clear();
        _all.addAll(items);
        _page = page;
        _hasMore = items.length == 20; // notificationsPageSize
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _markAllRead() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;
    await ref.read(notificationServiceProvider).markAllAsRead(userId);
    ref.read(unreadCountProvider.notifier).state = 0;
    await _loadPage(1);
  }

  @override
  Widget build(BuildContext context) {
    // Also prepend any realtime notifications
    final realtime = ref.watch(realtimeNotificationProvider);

    // Merge realtime into list (dedup by id)
    final existingIds = _all.map((n) => n.id).toSet();
    final merged = [
      ...realtime.where((n) => !existingIds.contains(n.id)),
      ..._all,
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('الإشعارات'),
        actions: [
          if (merged.any((n) => !n.isRead))
            TextButton(
              onPressed: _markAllRead,
              child: const Text(
                'قراءة الكل',
                style: TextStyle(color: AppColors.primary, fontSize: 12),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _loadPage(1),
          ),
        ],
      ),
      body: merged.isEmpty && _loading
          ? ListView.builder(
              itemCount: 6,
              itemBuilder: (_, __) => const TaskCardShimmer(),
            )
          : merged.isEmpty
              ? const EmptyStateWidget(
                  icon: Icons.notifications_off_outlined,
                  title: 'لا توجد إشعارات',
                  subtitle: 'ستظهر إشعاراتك هنا',
                )
              : Column(
                  children: [
                    Expanded(
                      child: RefreshIndicator(
                        color: AppColors.primary,
                        backgroundColor: AppColors.card,
                        onRefresh: () => _loadPage(1),
                        child: ListView.builder(
                          itemCount: merged.length + (_hasMore ? 1 : 0),
                          padding: const EdgeInsets.only(top: 8, bottom: 16),
                          itemBuilder: (ctx, i) {
                            if (i == merged.length) {
                              return Padding(
                                padding: const EdgeInsets.all(16),
                                child: Center(
                                  child: _loading
                                      ? const CircularProgressIndicator(
                                          color: AppColors.primary)
                                      : TextButton(
                                          onPressed: () => _loadPage(_page + 1),
                                          child: const Text('تحميل المزيد',
                                              style: TextStyle(
                                                  color: AppColors.primary)),
                                        ),
                                ),
                              );
                            }
                            final notif = merged[i];
                            return _NotificationTile(
                              notification: notif,
                              onTap: () => _handleTap(notif),
                              onDismiss: () => _dismiss(notif),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  void _handleTap(NotificationModel notif) {
    if (!notif.isRead) {
      ref.read(notificationServiceProvider).markAsRead(notif.id);
      ref.read(unreadCountProvider.notifier).update((c) => c > 0 ? c - 1 : 0);
    }
    if (notif.link != null && notif.link!.isNotEmpty) {
      final appRoute =
          NotificationNavigationService.webLinkToAppRoute(notif.link);
      try {
        context.go(appRoute);
      } catch (_) {}
    }
  }

  void _dismiss(NotificationModel notif) {
    ref.read(notificationServiceProvider).deleteNotification(notif.id);
    setState(() => _all.removeWhere((n) => n.id == notif.id));
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final isRead = notification.isRead;

    return Dismissible(
      key: ValueKey(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.error,
        child: const Icon(Icons.delete_outline_rounded,
            color: Colors.white, size: 22),
      ),
      onDismissed: (_) => onDismiss(),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isRead ? AppColors.card : AppColors.spaceMid,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isRead
                  ? AppColors.border
                  : AppColors.primary.withOpacity(0.3),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // أيقونة النوع
              Container(
                width: 40,
                height: 40,
                margin: const EdgeInsets.only(left: 10, top: 2),
                decoration: BoxDecoration(
                  color: NotificationTypeIcon.getColor(
                          notification.notificationType)
                      .withOpacity(0.13),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  NotificationTypeIcon.getIcon(notification.notificationType),
                  size: 18,
                  color: NotificationTypeIcon.getColor(
                      notification.notificationType),
                ),
              ),
              // Unread dot
              Padding(
                padding: const EdgeInsets.only(top: 5, left: 8),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isRead ? Colors.transparent : AppColors.primary,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: TextStyle(
                        color: AppColors.foreground,
                        fontSize: 13,
                        fontWeight: isRead ? FontWeight.w500 : FontWeight.w700,
                      ),
                    ),
                    if (notification.message != null &&
                        notification.message!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        notification.message!,
                        style: const TextStyle(
                            color: AppColors.foregroundMuted, fontSize: 12),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      AppDateFormatter.timeAgo(notification.createdAt),
                      style: const TextStyle(
                          color: AppColors.mutedForeground, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
