import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../models/task_model.dart';
import '../../providers/project_provider.dart';
import '../../services/project_service.dart';
import '../../utils/app_date_formatter.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/task/task_card.dart';
import '../tasks/task_review_bottom_sheet.dart';

class ProjectDetailsScreen extends ConsumerWidget {
  final String projectId;

  const ProjectDetailsScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsAsync = ref.watch(projectDetailsProvider(projectId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('تفاصيل المشروع'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(projectDetailsProvider(projectId)),
          ),
        ],
      ),
      body: detailsAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, _) => AppErrorWidget(
          message: 'تعذر تحميل المشروع',
          onRetry: () => ref.invalidate(projectDetailsProvider(projectId)),
        ),
        data: (data) {
          if (data == null) {
            return const EmptyStateWidget(
              icon: Icons.folder_off_outlined,
              title: 'المشروع غير موجود',
            );
          }
          return _ProjectDetailsBody(data: data);
        },
      ),
    );
  }
}

class _ProjectDetailsBody extends StatelessWidget {
  final ProjectWithTasks data;

  const _ProjectDetailsBody({required this.data});

  @override
  Widget build(BuildContext context) {
    final project = data.project;
    final progress = project.progressPercentage / 100;

    return CustomScrollView(
      slivers: [
        // ── Project info header ───────────────────────────
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  project.name,
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (project.description != null &&
                    project.description!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    project.description!,
                    style: const TextStyle(
                        color: AppColors.foregroundMuted, fontSize: 13),
                  ),
                ],
                const SizedBox(height: 14),
                // Progress
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: AppColors.spaceMid,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${project.progressPercentage.toStringAsFixed(0)}%',
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _InfoChip(
                      icon: Icons.task_outlined,
                      label:
                          '${project.completedTaskCount}/${project.taskCount} مهمة',
                    ),
                    if (project.department != null) ...[
                      const SizedBox(width: 10),
                      _InfoChip(
                          icon: Icons.business_rounded,
                          label: project.department!),
                    ],
                    if (project.endDate != null) ...[
                      const SizedBox(width: 10),
                      _InfoChip(
                        icon: Icons.event_rounded,
                        label:
                            'ينتهي ${AppDateFormatter.formatDate(project.endDate)}',
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),

        // ── Tasks header ──────────────────────────────────
        if (data.tasks.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  const Icon(Icons.layers_rounded,
                      size: 16, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    'مهام المشروع (${data.tasks.length})',
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),

        // ── Tasks list ────────────────────────────────────
        if (data.tasks.isEmpty)
          const SliverFillRemaining(
            child: EmptyStateWidget(
              icon: Icons.task_alt_outlined,
              title: 'لا توجد مهام',
              subtitle: 'لم يتم إضافة مهام لهذا المشروع بعد',
            ),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (ctx, i) {
                final task = data.tasks[i];
                final canReview = task.status == 'client_review';
                return Stack(
                  children: [
                    TaskCard(
                      task: task,
                      onTap: () => context.go('/tasks/${task.id}'),
                    ),
                    if (canReview)
                      Positioned(
                        left: 24,
                        bottom: 14,
                        child: ElevatedButton.icon(
                          onPressed: () => showModalBottomSheet(
                            context: ctx,
                            isScrollControlled: true,
                            backgroundColor: AppColors.spaceDeep,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(20)),
                            ),
                            builder: (_) => TaskReviewBottomSheet(task: task),
                          ),
                          icon:
                              const Icon(Icons.rate_review_outlined, size: 14),
                          label: const Text('مراجعة',
                              style: TextStyle(fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.primaryForeground,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ),
                  ],
                );
              },
              childCount: data.tasks.length,
            ),
          ),

        const SliverPadding(padding: EdgeInsets.only(bottom: 20)),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppColors.mutedForeground),
        const SizedBox(width: 4),
        Text(
          label,
          style:
              const TextStyle(color: AppColors.mutedForeground, fontSize: 11),
        ),
      ],
    );
  }
}
