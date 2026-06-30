import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../models/task_model.dart';
import '../../utils/app_date_formatter.dart';
import '../../utils/status_utils.dart';
import '../../widgets/task/task_status_badge.dart';
import '../../widgets/task/task_type_badge.dart';

/// Full-detail expansion sheet for a client request.
/// Opened when the user taps a request card in [RequestsScreen].
class RequestDetailsBottomSheet extends StatelessWidget {
  final TaskModel request;

  const RequestDetailsBottomSheet({super.key, required this.request});

  static Future<void> show(BuildContext context, TaskModel request) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RequestDetailsBottomSheet(request: request),
    );
  }

  // ── Helpers ───────────────────────────────────────────────
  String _departmentLabel(String? dep) => switch (dep) {
        'photography' => 'Photography — تصوير',
        'content' => 'Content — محتوى',
        'design' => 'Design — تصميم',
        'social_media' => 'Social Media — سوشيال ميديا',
        _ => dep ?? '—',
      };

  String _requestTypeLabel(String? type) => switch (type) {
        'new_content' => 'محتوى جديد',
        'modification' => 'تعديل على محتوى سابق',
        'urgent' => 'طلب عاجل 🔴',
        _ => type ?? '—',
      };

  Color _requestTypeColor(String? type) => switch (type) {
        'urgent' => AppColors.error,
        'modification' => AppColors.warning,
        _ => AppColors.primary,
      };

  @override
  Widget build(BuildContext context) {
    final statusColor =
        StatusUtils.requestStatusColor(request.requestStatus ?? '');
    final statusLabel =
        StatusUtils.requestStatusLabel(request.requestStatus ?? '', isAr: true);

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.spaceDeep,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // ── Handle ──────────────────────────────────
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 4),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // ── Header ──────────────────────────────────
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.inbox_rounded,
                          color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'تفاصيل الطلب',
                        style: TextStyle(
                          color: AppColors.foreground,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: statusColor.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(color: AppColors.border, height: 1),

              // ── Scrollable content ───────────────────────
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  children: [
                    // ── Title ─────────────────────────────
                    Text(
                      request.title,
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── Type + Department badges ──────────
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (request.taskType != null)
                          TaskTypeBadge(type: request.taskType!),
                        if (request.requestType != null)
                          _Badge(
                            label: _requestTypeLabel(request.requestType),
                            color: _requestTypeColor(request.requestType),
                            icon: Icons.category_rounded,
                          ),
                        if (request.department != null)
                          _Badge(
                            label: _departmentLabel(request.department),
                            color: AppColors.secondary,
                            borderColor: AppColors.border,
                            icon: Icons.business_rounded,
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Description ───────────────────────
                    if (request.description != null &&
                        request.description!.isNotEmpty) ...[
                      _SectionTitle(title: 'وصف الطلب'),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          request.description!,
                          style: const TextStyle(
                            color: AppColors.foreground,
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // ── Details grid ──────────────────────
                    _SectionTitle(title: 'معلومات الطلب'),
                    const SizedBox(height: 10),
                    _DetailsGrid(request: request),
                    const SizedBox(height: 20),

                    // ── Rejection reason (if rejected) ────
                    if (request.requestStatus == 'rejected' &&
                        request.rejectionReason != null &&
                        request.rejectionReason!.isNotEmpty) ...[
                      _SectionTitle(title: 'سبب الرفض', isAlert: true),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.info_outline_rounded,
                                color: AppColors.error, size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                request.rejectionReason!,
                                style: const TextStyle(
                                  color: AppColors.error,
                                  fontSize: 13,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // ── Assigned to ───────────────────────
                    if (request.assignedUserName != null) ...[
                      _SectionTitle(title: 'مسؤول الطلب'),
                      const SizedBox(height: 8),
                      _AssignedRow(request: request),
                      const SizedBox(height: 20),
                    ],

                    // ── Task link (if approved) ───────────
                    if (request.requestStatus == 'approved') ...[
                      _SectionTitle(title: 'حالة المهمة'),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.success.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_rounded,
                                color: AppColors.success, size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'تمت الموافقة على الطلب',
                                    style: TextStyle(
                                      color: AppColors.success,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  TaskStatusBadge(
                                      status: request.status, fontSize: 11),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // ── Bottom close button ───────────────────────
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.mutedForeground,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('إغلاق'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Details Grid ──────────────────────────────────────────
class _DetailsGrid extends StatelessWidget {
  final TaskModel request;

  const _DetailsGrid({required this.request});

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String, String, Color)>[
      (
        Icons.access_time_rounded,
        'تاريخ الإنشاء',
        AppDateFormatter.formatDate(request.createdAt),
        AppColors.mutedForeground,
      ),
      if (request.deadline != null)
        (
          Icons.event_rounded,
          'الموعد المطلوب',
          request.deadline!,
          request.isOverdue ? AppColors.error : AppColors.warning,
        ),
      if (request.projectName != null)
        (
          Icons.folder_rounded,
          'المشروع',
          request.projectName!,
          AppColors.primary,
        ),
      (
        Icons.update_rounded,
        'آخر تحديث',
        AppDateFormatter.timeAgo(request.updatedAt),
        AppColors.mutedForeground,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.6,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final item = items[i];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(item.$1, size: 14, color: item.$4),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(item.$2,
                        style: const TextStyle(
                            color: AppColors.mutedForeground, fontSize: 10)),
                    const SizedBox(height: 2),
                    Text(
                      item.$3,
                      style: TextStyle(
                        color: item.$4 == AppColors.mutedForeground
                            ? AppColors.foreground
                            : item.$4,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Assigned Row ──────────────────────────────────────────
class _AssignedRow extends StatelessWidget {
  final TaskModel request;

  const _AssignedRow({required this.request});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary.withValues(alpha: 0.15),
            backgroundImage: request.assignedUserAvatarUrl != null
                ? NetworkImage(request.assignedUserAvatarUrl!)
                : null,
            child: request.assignedUserAvatarUrl == null
                ? Text(
                    (request.assignedUserName ?? '?')[0].toUpperCase(),
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              request.assignedUserName ?? '—',
              style: const TextStyle(
                color: AppColors.foreground,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Icon(Icons.person_rounded,
              size: 16, color: AppColors.mutedForeground),
        ],
      ),
    );
  }
}

// ── Section Title ──────────────────────────────────────────
class _SectionTitle extends StatelessWidget {
  final String title;
  final bool isAlert;

  const _SectionTitle({required this.title, this.isAlert = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: isAlert ? AppColors.error : AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: isAlert ? AppColors.error : AppColors.foreground,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

// ── Small Badge ───────────────────────────────────────────
class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  final Color? borderColor;
  final IconData icon;

  const _Badge({
    required this.label,
    required this.color,
    required this.icon,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor ?? color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              size: 12,
              color: borderColor != null ? AppColors.mutedForeground : color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: borderColor != null ? AppColors.foreground : color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
