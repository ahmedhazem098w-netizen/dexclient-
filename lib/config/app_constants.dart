/// ثوابت عامة للتطبيق
class AppConstants {
  AppConstants._();

  // ── App Info ─────────────────────────────────────────────
  static const String appName = 'DEX-Agency';
  static const String appVersion = '1.0.0';

  // ── Supabase Tables ──────────────────────────────────────
  static const String tableClients = 'clients';
  static const String tableTasks = 'tasks';
  static const String tableProjects = 'projects';
  static const String tableAttachments = 'attachments';
  static const String tableComments = 'comments';
  static const String tableTransactions = 'transactions';
  static const String tableClientAccounts = 'client_accounts';
  static const String tablePackages = 'packages';
  static const String tableNotifications = 'notifications';
  static const String tableSchedules = 'schedules';
  static const String tableUsers = 'users';
  static const String tableUserFcmTokens = 'user_fcm_tokens';
  static const String tableConversations = 'conversations';
  static const String tableConversationParticipants =
      'conversation_participants';
  static const String tableMessages = 'messages';

  // ── Supabase Views ───────────────────────────────────────
  static const String viewClientAccountSummary = 'client_account_summary';
  static const String viewClientProjectsSummary = 'client_projects_summary';

  // ── Supabase RPCs ────────────────────────────────────────
  static const String rpcApproveTaskSafe = 'approve_task_safe';
  static const String rpcRejectTaskSafe = 'reject_task_safe';
  static const String rpcApproveScheduleByClient = 'approve_schedule_by_client';
  static const String rpcRejectScheduleByClient = 'reject_schedule_by_client';
  static const String rpcClaimFcmToken = 'claim_fcm_token';
  static const String rpcReleaseFcmToken = 'release_fcm_token';

  // ── Pagination ───────────────────────────────────────────
  static const int defaultPageSize = 15;
  static const int notificationsPageSize = 20;

  // ── Validation ───────────────────────────────────────────
  static const int minPasswordLength = 6;
  static const int minTitleLength = 3;
  static const int maxTitleLength = 200;
  static const int minDescriptionLength = 10;
  static const int minRevisionNotesLength = 10;
  static const int minScheduleRejectionReasonLength = 5;
  static const int maxScheduleRejectionReasonLength = 500;

  // ── Notification Channel ─────────────────────────────────
  static const String fcmChannelId = 'dex_client_channel';
  static const String fcmChannelName = 'DEX-Agency Notifications';
  static const String fcmChannelDescription = 'إشعارات تطبيق DEX للعملاء';

  // ── Local Storage Keys ───────────────────────────────────
  static const String keyLocale = 'app_locale';
  static const String keyThemeMode = 'app_theme_dark';
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keyNotificationSound = 'notification_sound';
  static const String keyBiometricEnabled = 'biometric_enabled';
  static const String keyCacheDashboard = 'cache_dashboard';
  static const String keyCacheTasks = 'cache_tasks';
  static const String keyCacheAccount = 'cache_account';
  static const String keyCacheTimestamp = 'cache_timestamp_';

  // ── Secure Storage Keys ──────────────────────────────────
  static const String keyFcmToken = 'fcm_device_token';

  // ── Realtime Channel ─────────────────────────────────────
  static const String realtimeChannelPrefix = 'user-notifications-';

  // ── Connectivity ─────────────────────────────────────────
  static const int reconnectMaxAttempts = 5;
  static const int reconnectBaseDelaySeconds = 2;
}
