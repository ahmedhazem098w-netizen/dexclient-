import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../services/notification_navigation_service.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/tasks/tasks_screen.dart';
import '../screens/tasks/task_details_screen.dart';
import '../screens/revisions/revisions_screen.dart';
import '../screens/account/account_screen.dart';
import '../screens/account/transaction_history_screen.dart';
import '../screens/requests/requests_screen.dart';
import '../screens/requests/create_request_screen.dart';
import '../screens/schedule/schedule_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/chat/chat_detail_screen.dart';
import '../widgets/common/app_scaffold.dart';
import '../widgets/pwa/ios_pwa_onboarding_host.dart';

/// مسارات التطبيق
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String tasks = '/tasks';
  static const String taskDetails = '/tasks/:taskId';
  static const String revisions = '/revisions';
  static const String projects = '/projects';
  static const String projectDetails = '/projects/:projectId';
  static const String account = '/account';
  static const String transactions = '/account/transactions';
  static const String requests = '/requests';
  static const String createRequest = '/requests/create';
  static const String schedule = '/schedule';
  static const String notifications = '/notifications';
  static const String settings = '/settings';
  static const String profile = '/profile';
  static const String chat = '/chat';
  static const String chatDetail = '/chat/:conversationId';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final isAuthenticated = authState.valueOrNull?.session != null;
      final isOnAuth = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.splash;

      if (!isAuthenticated && !isOnAuth) {
        return AppRoutes.login;
      }
      return null;
    },
    routes: [
      // ── Splash ──────────────────────────────────────────
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const SplashScreen(),
      ),

      // ── Auth ────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const IosPwaOnboardingHost(
          child: LoginScreen(),
        ),
      ),
      // ── Main Shell (Bottom Nav) ──────────────────────────
      ShellRoute(
        builder: (context, state, child) => IosPwaOnboardingHost(
          child: AppScaffold(child: child),
        ),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (_, __) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.tasks,
            builder: (_, __) => const TasksScreen(),
            routes: [
              GoRoute(
                path: ':taskId',
                builder: (_, state) => TaskDetailsScreen(
                  taskId: state.pathParameters['taskId']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.revisions,
            builder: (_, __) => const RevisionsScreen(),
          ),
          GoRoute(
            path: AppRoutes.account,
            builder: (_, __) => const AccountScreen(),
            routes: [
              GoRoute(
                path: 'transactions',
                builder: (_, __) => const TransactionHistoryScreen(),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.requests,
            builder: (_, __) => const RequestsScreen(),
            routes: [
              GoRoute(
                path: 'create',
                builder: (_, __) => const CreateRequestScreen(),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.schedule,
            builder: (_, __) => const ScheduleScreen(),
          ),
          GoRoute(
            path: AppRoutes.notifications,
            builder: (_, __) => const NotificationsScreen(),
          ),
          GoRoute(
            path: AppRoutes.chat,
            builder: (_, __) => const ChatScreen(),
            routes: [
              GoRoute(
                path: ':conversationId',
                builder: (_, state) => ChatDetailScreen(
                  conversationId: state.pathParameters['conversationId']!,
                  otherUserName: state.uri.queryParameters['name'],
                ),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.settings,
            builder: (_, __) => const SettingsScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (_, __) => const ProfileScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'الصفحة غير موجودة',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context.go(AppRoutes.dashboard),
              child: const Text('العودة للرئيسية'),
            ),
          ],
        ),
      ),
    ),
  );

  // تسجيل الـ router في NotificationNavigationService للتنقل من خارج الـ Widget tree
  NotificationNavigationService.instance.setRouter(router);
  return router;
});
