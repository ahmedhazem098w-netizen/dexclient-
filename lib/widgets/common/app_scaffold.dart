import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../config/routes.dart';
import '../../models/notification_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/chat_provider.dart';
import '../../services/notification_navigation_service.dart';
import '../../services/push_notification_service.dart';
import '../notification/notification_banner.dart';
import 'connectivity_banner.dart';

class AppScaffold extends ConsumerStatefulWidget {
  final Widget child;

  const AppScaffold({super.key, required this.child});

  @override
  ConsumerState<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends ConsumerState<AppScaffold> {
  static const List<_NavItem> _items = [
    _NavItem(
      label: 'الرئيسية',
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard_rounded,
      route: AppRoutes.dashboard,
    ),
    _NavItem(
      label: 'المهام',
      icon: Icons.task_outlined,
      activeIcon: Icons.task_rounded,
      route: AppRoutes.tasks,
    ),
    _NavItem(
      label: 'حسابي',
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet_rounded,
      route: AppRoutes.account,
    ),
    _NavItem(
      label: 'الشات',
      icon: Icons.chat_bubble_outline_rounded,
      activeIcon: Icons.chat_bubble_rounded,
      route: AppRoutes.chat,
      showBadge: true,
    ),
    _NavItem(
      label: 'الجدولة',
      icon: Icons.calendar_month_outlined,
      activeIcon: Icons.calendar_month_rounded,
      route: AppRoutes.schedule,
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initNotifications());
  }

  /// يتأكد إن المستخدم الحالي لم يتغير أثناء العمليات غير المتزامنة
  bool _isSameSession(String userId) {
    final currentSession = ref.read(currentSessionProvider);
    return mounted && currentSession?.user.id == userId;
  }

  Future<void> _initNotifications() async {
    if (!mounted) return;

    final session = ref.read(currentSessionProvider);
    if (session == null) return;

    final userId = session.user.id;

    // تهيئة Push Notification بشكل lazy بعد تسجيل الدخول
    try {
      await PushNotificationService.initialize();
      if (!_isSameSession(userId)) return;

      await PushNotificationService.requestPermissionAndSaveToken();
      if (!_isSameSession(userId)) return;

      await PushNotificationService.checkInitialMessage();
      if (!_isSameSession(userId)) return;
    } catch (e) {
      debugPrint('AppScaffold: push notification init failed - $e');
    }

    // تحميل عدد الإشعارات غير المقروءة
    try {
      final count =
          await ref.read(notificationServiceProvider).getUnreadCount(userId);

      if (_isSameSession(userId)) {
        ref.read(unreadCountProvider.notifier).state = count;
      }
    } catch (_) {}

    // تحميل عدد رسائل الشات غير المقروءة
    try {
      final chatCount =
          await ref.read(chatServiceProvider).getTotalUnreadCount(userId);

      if (_isSameSession(userId)) {
        ref.read(chatUnreadCountProvider.notifier).state = chatCount;
      }
    } catch (_) {}

    // بدء الاستماع للإشعارات الجديدة عبر Realtime
    if (_isSameSession(userId)) {
      ref.read(realtimeNotificationProvider.notifier).startListening(userId);
    }
  }

  /// استنتاج الـ tab النشط من مسار الـ URL الحالي
  int _getIndexForLocation(String location) {
    if (location.startsWith(AppRoutes.tasks)) return 1;
    if (location.startsWith(AppRoutes.account)) return 2;
    if (location.startsWith(AppRoutes.chat)) return 3;
    if (location.startsWith(AppRoutes.schedule)) return 4;
    return 0;
  }

  void _onTap(int index) {
    context.go(_items[index].route);
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = ref.watch(chatUnreadCountProvider);
    final location = GoRouterState.of(context).matchedLocation;
    final currentIndex = _getIndexForLocation(location);

    // استماع للإشعارات الجديدة لعرض Banner
    ref.listen<NotificationModel?>(pendingBannerProvider, (_, notif) {
      if (notif == null) return;
      // لا تعرض banner للشات لو المستخدم داخل شاشة الشات
      final isInChat = location.startsWith(AppRoutes.chat);
      if (notif.notificationType == 'chat' && isInChat) {
        Future.microtask(
          () => ref.read(pendingBannerProvider.notifier).state = null,
        );
        return;
      }
      _showInAppBanner(notif);
      // مسح بعد الاستهلاك
      Future.microtask(
        () => ref.read(pendingBannerProvider.notifier).state = null,
      );
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(child: widget.child),
          const ConnectivityBanner(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.spaceDeep,
          border: Border(
            top: BorderSide(color: AppColors.border, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: List.generate(_items.length, (i) {
                final item = _items[i];
                final isActive = currentIndex == i;
                return Expanded(
                  child: _NavButton(
                    item: item,
                    isActive: isActive,
                    badgeCount: item.showBadge ? unreadCount : 0,
                    onTap: () => _onTap(i),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  /// عرض in-app banner عند أعلى الشاشة
  void _showInAppBanner(NotificationModel notif) {
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: InAppNotificationBanner(
          notification: notif,
          onTap: () {
            entry.remove();
            final route =
                NotificationNavigationService.webLinkToAppRoute(notif.link);
            NotificationNavigationService.instance.handleRoute(route);
          },
          onDismiss: entry.remove,
        ),
      ),
    );
    overlay.insert(entry);
  }
}

class _NavButton extends StatelessWidget {
  final _NavItem item;
  final bool isActive;
  final int badgeCount;
  final VoidCallback onTap;

  const _NavButton({
    required this.item,
    required this.isActive,
    required this.badgeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.primary : AppColors.mutedForeground;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                isActive ? item.activeIcon : item.icon,
                color: color,
                size: 24,
              ),
              if (item.showBadge && badgeCount > 0)
                Positioned(
                  right: -8,
                  top: -6,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints:
                        const BoxConstraints(minWidth: 18, minHeight: 18),
                    child: Text(
                      badgeCount > 99 ? '99+' : '$badgeCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            item.label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String route;
  final bool showBadge;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.route,
    this.showBadge = false,
  });
}
