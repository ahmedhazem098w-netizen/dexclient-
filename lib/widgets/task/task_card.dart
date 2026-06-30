import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../models/task_model.dart';
import '../../utils/app_date_formatter.dart';
import 'task_status_badge.dart';
import 'task_type_badge.dart';

/// Card widget for a task — used in TasksScreen and RevisionScreen
class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback? onTap;

  const TaskCard({super.key, required this.task, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isOverdue = task.isOverdue;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: task.status == 'client_review'
                ? AppColors.statusClientReview.withValues(alpha: 0.5)
                : isOverdue
                    ? AppColors.error.withValues(alpha: 0.4)
                    : AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top bar with badges ─────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (task.taskType != null)
                    TaskTypeBadge(type: task.taskType!),
                  TaskStatusBadge(status: task.status),
                  PriorityBadge(priority: task.priority),
                ],
              ),
            ),

            // ── Title ────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                task.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            // ── Description ──────────────────────────────
            if (task.description != null && task.description!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                child: Text(
                  task.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 12,
                  ),
                ),
              ),

            const SizedBox(height: 10),
            const Divider(color: AppColors.border, height: 1),

            // ── Footer ───────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Row(
                children: [
                  // Assigned user avatar
                  if (task.assignedTo != null)
                    _UserAvatar(
                        avatarUrl: task.assignedUserAvatarUrl, size: 20),
                  const Spacer(),
                  // Attachments count
                  if (task.attachmentCount > 0)
                    _IconCount(
                      icon: Icons.attach_file_rounded,
                      count: task.attachmentCount,
                    ),
                  const SizedBox(width: 10),
                  // Comments count
                  if (task.commentCount > 0)
                    _IconCount(
                      icon: Icons.chat_bubble_outline_rounded,
                      count: task.commentCount,
                    ),
                  // Deadline
                  if (task.deadline != null) ...[
                    const SizedBox(width: 10),
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 12,
                      color: isOverdue
                          ? AppColors.error
                          : AppColors.mutedForeground,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      AppDateFormatter.formatIso(task.deadline),
                      style: TextStyle(
                        fontSize: 11,
                        color: isOverdue
                            ? AppColors.error
                            : AppColors.mutedForeground,
                        fontWeight:
                            isOverdue ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  final String? avatarUrl;
  final double size;

  const _UserAvatar({this.avatarUrl, required this.size});

  @override
  Widget build(BuildContext context) {
    if (avatarUrl != null && avatarUrl!.isNotEmpty) {
      return CircleAvatar(
        radius: size / 2,
        backgroundImage: CachedNetworkImageProvider(avatarUrl!),
      );
    }
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.spaceMid,
      child: Icon(Icons.person_rounded,
          size: size * 0.7, color: AppColors.mutedForeground),
    );
  }
}

class _IconCount extends StatelessWidget {
  final IconData icon;
  final int count;

  const _IconCount({required this.icon, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppColors.mutedForeground),
        const SizedBox(width: 3),
        Text(
          '$count',
          style:
              const TextStyle(fontSize: 11, color: AppColors.mutedForeground),
        ),
      ],
    );
  }
}

/// Stats card for task/request counts (used in Dashboard + Tasks screen)
class StatsCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final IconData icon;

  const StatsCard({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            '$value',
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 11,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
