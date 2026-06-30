import 'package:go_router/go_router.dart';

/// Singleton للتنقل داخل التطبيق من خارج الـ Widget tree
/// (مثل: الضغط على Push Notification وهو في الخلفية أو مغلق)
class NotificationNavigationService {
  NotificationNavigationService._();
  static final NotificationNavigationService instance =
      NotificationNavigationService._();

  GoRouter? _router;

  /// مسار معلَّق إذا وصل قبل تسجيل الـ Router
  /// (مثل: الضغط على إشعار من terminated state يُطلق onLocalNotificationTapped
  ///  قبل أن يبني الـ Widget tree الـ routerProvider)
  String? _pendingRoute;

  /// يُستدعى مرة واحدة عند إنشاء GoRouter في routes.dart
  void setRouter(GoRouter router) {
    _router = router;
    // تشغيل أي مسار كان معلَّقاً
    final pending = _pendingRoute;
    if (pending != null) {
      _pendingRoute = null;
      Future.microtask(() => _navigateTo(pending));
    }
  }

  /// التنقل لمسار داخل التطبيق
  /// إذا لم يكن الـ Router جاهزاً بعد، يُخزَّن المسار ويُنفَّذ عند التسجيل
  void handleRoute(String route) {
    if (_router == null) {
      _pendingRoute = route;
      return;
    }
    _navigateTo(route);
  }

  void _navigateTo(String route) {
    try {
      _router!.go(route);
    } catch (_) {}
  }

  /// تحويل رابط الويب (من Supabase notification.link) لمسار التطبيق
  static String webLinkToAppRoute(String? webLink) {
    if (webLink == null || webLink.isEmpty) return '/dashboard';

    final uri = Uri.tryParse(webLink);
    final path = uri?.path ?? webLink;
    final segments = path.split('/').where((s) => s.isNotEmpty).toList();

    // /client/tasks/[id] → /tasks/[id]
    // /client/account   → /account
    // /client           → /dashboard
    if (segments.isNotEmpty && segments[0] == 'client') {
      if (segments.length == 1) return '/dashboard';
      final sub = segments[1];
      switch (sub) {
        case 'tasks':
          if (segments.length >= 3) return '/tasks/${segments[2]}';
          return '/tasks';
        case 'account':
          return '/account';
        case 'schedule':
          return '/schedule';
        case 'revisions':
          return '/revisions';
        case 'projects':
          return '/tasks';
        case 'requests':
          return '/requests';
        case 'notifications':
          return '/notifications';
        case 'chat':
          if (segments.length >= 3) return '/chat/${segments[2]}';
          return '/chat';
        default:
          return '/dashboard';
      }
    }

    // إذا كان المسار مباشراً مثل /tasks أو /account
    if (webLink.startsWith('/')) return webLink;

    return '/dashboard';
  }
}
