import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../config/routes.dart';
import '../../providers/cache_provider.dart';
import '../../providers/client_provider.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/task_provider.dart';
import '../../utils/app_date_formatter.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/task/task_card.dart';
import '../tasks/task_review_bottom_sheet.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clientAsync = ref.watch(clientProfileProvider);
    final reviewTasksAsync = ref.watch(tasksForReviewProvider);
    final requestStatsAsync = ref.watch(requestStatsProvider);
    final cacheLastUpdated = ref.watch(dashboardCacheLastUpdatedProvider);
    final isOnline = ref.watch(isOnlineProvider);
    final unreadNotifications = ref.watch(unreadCountProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.card,
        onRefresh: () async {
          ref.invalidate(clientProfileProvider);
          ref.invalidate(tasksForReviewProvider);
          ref.invalidate(requestStatsProvider);
        },
        child: CustomScrollView(
          slivers: [
            // ── AppBar ──────────────────────────────────
            SliverAppBar(
              pinned: true,
              backgroundColor: AppColors.background,
              expandedHeight: 100,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                title: clientAsync.when(
                  data: (client) => Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'مرحباً، ${client?.name ?? 'عميلنا العزيز'}',
                        style: const TextStyle(
                          color: AppColors.foreground,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        AppDateFormatter.formatDate(DateTime.now()),
                        style: const TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 11,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const Text(
                    'لوحة التحكم',
                    style: TextStyle(color: AppColors.foreground, fontSize: 16),
                  ),
                ),
              ),
              actions: [
                IconButton(
                  icon: Badge(
                    isLabelVisible: unreadNotifications > 0,
                    label: Text(
                      unreadNotifications > 99 ? '99+' : '$unreadNotifications',
                    ),
                    child: const Icon(Icons.notifications_outlined,
                        color: AppColors.foreground),
                  ),
                  onPressed: () => context.go(AppRoutes.notifications),
                ),
                IconButton(
                  icon: const Icon(Icons.settings_outlined,
                      color: AppColors.foreground),
                  onPressed: () => context.go(AppRoutes.settings),
                ),
              ],
            ),

            // ── Profile Error ────────────────────────────
            if (clientAsync.hasError)
              SliverToBoxAdapter(
                child: AppErrorWidget(
                  message: 'حسابك غير مرتبط بملف عميل. تواصل مع الإدارة.',
                  onRetry: () => ref.invalidate(clientProfileProvider),
                ),
              ),

            // ── Request Stats ────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text(
                  'إحصائيات الطلبات',
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: requestStatsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: StatsRowShimmer(count: 4),
                ),
                error: (_, __) {
                  // نعرض رسالة "بيانات محفوظة" عند انقطاع الاتصال
                  if (cacheLastUpdated != null) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: AppColors.warning.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.cloud_off_rounded,
                                size: 14, color: AppColors.warning),
                            const SizedBox(width: 6),
                            Text(
                              'بيانات محفوظة — آخر تحديث $cacheLastUpdated',
                              style: const TextStyle(
                                color: AppColors.warning,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
                data: (stats) {
                  if (stats.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // إشارة "بيانات محفوظة" تظهر مع الأرقام عند الأوف-لاين
                      if (!isOnline && cacheLastUpdated != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color:
                                      AppColors.warning.withValues(alpha: 0.4)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.cloud_off_rounded,
                                    size: 14, color: AppColors.warning),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'بيانات محفوظة — آخر تحديث $cacheLastUpdated',
                                    style: const TextStyle(
                                      color: AppColors.warning,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: StatsCard(
                                label: 'إجمالي الطلبات',
                                value: stats['total'] ?? 0,
                                color: AppColors.info,
                                icon: Icons.send_rounded,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: StatsCard(
                                label: 'قيد الانتظار',
                                value: stats['pending'] ?? 0,
                                color: AppColors.warning,
                                icon: Icons.hourglass_empty_rounded,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: StatsCard(
                                label: 'موافق عليها',
                                value: stats['approved'] ?? 0,
                                color: AppColors.success,
                                icon: Icons.check_circle_outline_rounded,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: StatsCard(
                                label: 'مرفوضة',
                                value: stats['rejected'] ?? 0,
                                color: AppColors.error,
                                icon: Icons.cancel_outlined,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            // ── Tasks Pending Review ─────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Row(
                  children: [
                    Container(
                      width: 3,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppColors.statusClientReview,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'مهام تحتاج مراجعتك',
                      style: TextStyle(
                        color: AppColors.foreground,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            reviewTasksAsync.when(
              loading: () => SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, __) => const TaskCardShimmer(),
                  childCount: 3,
                ),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: AppErrorWidget(
                  message: 'تعذر تحميل المهام',
                  onRetry: () => ref.invalidate(tasksForReviewProvider),
                ),
              ),
              data: (tasks) {
                if (tasks.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: EmptyStateWidget(
                        icon: Icons.task_alt_rounded,
                        title: 'لا توجد مهام معلقة',
                        subtitle: 'كل المهام تمت مراجعتها',
                      ),
                    ),
                  );
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => TaskCard(
                      task: tasks[i],
                      onTap: () => showModalBottomSheet(
                        context: ctx,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => TaskReviewBottomSheet(task: tasks[i]),
                      ),
                    ),
                    childCount: tasks.length,
                  ),
                );
              },
            ),

            // ── My Requests ──────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                child: Row(
                  children: [
                    Container(
                      width: 3,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'طلباتي',
                      style: TextStyle(
                        color: AppColors.foreground,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.requests),
                      child: const Text(
                        'عرض الكل',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => context.go(AppRoutes.createRequest),
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('طلب جديد',
                          style: TextStyle(fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.primaryForeground,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _RequestsSection(),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

// ── Requests mini-list ────────────────────────────────────
class _RequestsSection extends ConsumerWidget {
  const _RequestsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(
      requestListProvider(
        const RequestListParams(),
      ),
    );

    return requestsAsync.when(
      loading: () => SliverList(
        delegate: SliverChildBuilderDelegate(
          (_, __) => const TaskCardShimmer(),
          childCount: 2,
        ),
      ),
      error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
      data: (result) {
        if (result.isEmpty) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: EmptyStateWidget(
                icon: Icons.inbox_rounded,
                title: 'لا توجد طلبات بعد',
                subtitle: 'ابدأ بإنشاء أول طلب',
              ),
            ),
          );
        }
        // Show latest 5 requests in Dashboard
        final requests = result.take(5).toList();
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (ctx, i) => TaskCard(
              task: requests[i],
              onTap: () => context.go(
                '/tasks/${requests[i].id}',
              ),
            ),
            childCount: requests.length,
          ),
        );
      },
    );
  }
}
