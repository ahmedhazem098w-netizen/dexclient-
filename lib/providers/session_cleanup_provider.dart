import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/cache_service.dart';
import 'account_provider.dart';
import 'auth_provider.dart';
import 'chat_provider.dart';
import 'client_provider.dart';
import 'locale_provider.dart';
import 'notification_provider.dart';
import 'project_provider.dart';
import 'schedule_provider.dart';
import 'task_provider.dart';

Future<void> signOutAndClearSession(WidgetRef ref) async {
  try {
    ref.read(realtimeNotificationProvider.notifier).stopListening();
  } catch (_) {}

  try {
    await ref.read(authServiceProvider).signOut();
  } finally {
    await clearSessionState(ref);
  }
}

Future<void> clearSessionState(WidgetRef ref) async {
  ref.read(unreadCountProvider.notifier).state = 0;
  ref.read(pendingBannerProvider.notifier).state = null;
  ref.read(chatUnreadCountProvider.notifier).state = 0;
  ref.read(selectedAccountIndexProvider.notifier).state = 0;

  try {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await CacheService.instance.clearAll(prefs);
  } catch (_) {}

  ref.invalidate(clientIdProvider);
  ref.invalidate(clientProfileProvider);
  ref.invalidate(clientAccountsProvider);
  ref.invalidate(selectedAccountProvider);
  ref.invalidate(clientTransactionsProvider);
  ref.invalidate(tasksForReviewProvider);
  ref.invalidate(clientRevisionsProvider);
  ref.invalidate(taskStatsProvider);
  ref.invalidate(requestStatsProvider);
  ref.invalidate(taskListProvider);
  ref.invalidate(taskDetailsProvider);
  ref.invalidate(requestListProvider);
  ref.invalidate(clientProjectsProvider);
  ref.invalidate(projectDetailsProvider);
  ref.invalidate(clientSchedulesProvider);
  ref.invalidate(schedulesForDayProvider);
  ref.invalidate(pendingScheduleApprovalProvider);
  ref.invalidate(notificationsListProvider);
  ref.invalidate(realtimeNotificationProvider);
  ref.invalidate(conversationsProvider);
  ref.invalidate(messagesProvider);
}
