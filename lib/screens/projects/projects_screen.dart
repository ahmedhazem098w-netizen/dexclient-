import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../models/project_model.dart';
import '../../providers/project_provider.dart';
import '../../utils/app_date_formatter.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/shimmer_loading.dart';

class ProjectsScreen extends ConsumerWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectsAsync = ref.watch(clientProjectsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('مشاريعي'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(clientProjectsProvider),
          ),
        ],
      ),
      body: projectsAsync.when(
        loading: () => ListView.builder(
          itemCount: 4,
          itemBuilder: (_, __) => const TaskCardShimmer(),
        ),
        error: (e, _) => AppErrorWidget(
          message: 'تعذر تحميل المشاريع',
          onRetry: () => ref.invalidate(clientProjectsProvider),
        ),
        data: (projects) {
          if (projects.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.folder_open_outlined,
              title: 'لا توجد مشاريع',
              subtitle: 'ليس لديك مشاريع نشطة حالياً',
            );
          }

          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.card,
            onRefresh: () async => ref.invalidate(clientProjectsProvider),
            child: ListView.builder(
              itemCount: projects.length,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              itemBuilder: (ctx, i) => _ProjectCard(
                project: projects[i],
                onTap: () => context.go('/projects/${projects[i].id}'),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final ProjectModel project;
  final VoidCallback onTap;

  const _ProjectCard({required this.project, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final progress = project.progressPercentage / 100;
    final statusColor = _statusColor(project.status);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    project.name,
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (project.status != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _statusLabel(project.status!),
                      style: TextStyle(
                          color: statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
            if (project.description != null &&
                project.description!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                project.description!,
                style: const TextStyle(
                    color: AppColors.foregroundMuted, fontSize: 12),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 12),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: AppColors.spaceMid,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  '${project.completedTaskCount}/${project.taskCount} مهمة',
                  style: const TextStyle(
                      color: AppColors.mutedForeground, fontSize: 11),
                ),
                const Spacer(),
                Text(
                  '${(project.progressPercentage).toStringAsFixed(0)}%',
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
            if (project.endDate != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.event_rounded,
                      size: 13, color: AppColors.mutedForeground),
                  const SizedBox(width: 4),
                  Text(
                    'ينتهي: ${AppDateFormatter.formatDate(project.endDate)}',
                    style: const TextStyle(
                        color: AppColors.mutedForeground, fontSize: 11),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'active':
        return AppColors.success;
      case 'completed':
        return AppColors.primary;
      case 'paused':
        return AppColors.warning;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.mutedForeground;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'active':
        return 'نشط';
      case 'completed':
        return 'مكتمل';
      case 'paused':
        return 'متوقف';
      case 'cancelled':
        return 'ملغي';
      default:
        return status;
    }
  }
}
