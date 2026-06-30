import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../config/routes.dart';
import '../../providers/task_provider.dart';
import '../../utils/app_date_formatter.dart';
import '../../utils/status_utils.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/task/task_card.dart';
import 'request_details_bottom_sheet.dart';

class RequestsScreen extends ConsumerStatefulWidget {
  const RequestsScreen({super.key});

  @override
  ConsumerState<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends ConsumerState<RequestsScreen> {
  String? _filterStatus;
  String? _filterType;
  String? _filterDepartment;

  static const _statusOptions = [
    (null, 'الكل'),
    ('pending_approval', 'بانتظار الموافقة'),
    ('approved', 'معتمدة'),
    ('rejected', 'مرفوضة'),
  ];

  static const _requestTypeOptions = [
    (null, 'كل الأنواع'),
    ('new_task', 'مهمة جديدة'),
    ('modification', 'تعديل'),
  ];

  static const _departmentOptions = [
    (null, 'كل الأقسام'),
    ('photography', 'تصوير'),
    ('content', 'محتوى'),
    ('design', 'تصميم'),
    ('social_media', 'سوشيال'),
  ];

  @override
  Widget build(BuildContext context) {
    final params = RequestListParams(
      requestStatus: _filterStatus,
      requestType: _filterType,
      department: _filterDepartment,
    );
    final requestsAsync = ref.watch(requestListProvider(params));
    final statsAsync = ref.watch(requestStatsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('طلباتي'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push(AppRoutes.createRequest),
            tooltip: 'طلب جديد',
          ),
        ],
      ),
      body: Column(
        children: [
          // -- Stats row --------------------------------
          statsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: StatsRowShimmer(count: 3),
            ),
            error: (_, __) => const SizedBox.shrink(),
            data: (stats) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: StatsCard(
                      label: 'الإجمالي',
                      value: stats['total'] ?? 0,
                      color: AppColors.mutedForeground,
                      icon: Icons.list_alt_rounded,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: StatsCard(
                      label: 'بانتظار',
                      value: stats['pending'] ?? 0,
                      color: AppColors.warning,
                      icon: Icons.hourglass_top_rounded,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: StatsCard(
                      label: 'معتمدة',
                      value: stats['approved'] ?? 0,
                      color: AppColors.success,
                      icon: Icons.check_circle_outline_rounded,
                    ),
                  ),
                  const SizedBox(width: 6),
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
          ),

          // -- Filter chips ------------------------------
          _FilterSection(
            statusOptions: _statusOptions,
            selectedStatus: _filterStatus,
            requestTypeOptions: _requestTypeOptions,
            selectedType: _filterType,
            departmentOptions: _departmentOptions,
            selectedDepartment: _filterDepartment,
            onStatusChanged: (v) => setState(() => _filterStatus = v),
            onTypeChanged: (v) => setState(() => _filterType = v),
            onDepartmentChanged: (v) => setState(() => _filterDepartment = v),
          ),

          // -- Requests list ----------------------------
          Expanded(
            child: requestsAsync.when(
              loading: () => ListView.builder(
                itemCount: 5,
                itemBuilder: (_, __) => const TaskCardShimmer(),
              ),
              error: (e, _) => AppErrorWidget(
                message: 'تعذر تحميل الطلبات',
                onRetry: () => ref.invalidate(requestListProvider(params)),
              ),
              data: (requests) {
                if (requests.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.inbox_outlined,
                    title: 'لا توجد طلبات',
                    subtitle: _filterStatus == null
                        ? 'لم تقم بأي طلبات بعد'
                        : 'لا توجد طلبات بهذه الفلاتر',
                    action: _filterStatus != null
                        ? TextButton(
                            onPressed: () =>
                                setState(() => _filterStatus = null),
                            child: const Text('إلغاء الفلتر'),
                          )
                        : ElevatedButton.icon(
                            onPressed: () =>
                                context.push(AppRoutes.createRequest),
                            icon: const Icon(Icons.add_rounded, size: 16),
                            label: const Text('طلب جديد'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.background,
                            ),
                          ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  backgroundColor: AppColors.card,
                  onRefresh: () async {
                    ref.invalidate(requestListProvider(params));
                    ref.invalidate(requestStatsProvider);
                  },
                  child: ListView.builder(
                    itemCount: requests.length,
                    padding: const EdgeInsets.only(top: 8, bottom: 16),
                    itemBuilder: (ctx, i) {
                      final req = requests[i];
                      final statusColor = StatusUtils.requestStatusColor(
                          req.requestStatus ?? '');
                      final statusLabel = StatusUtils.requestStatusLabel(
                          req.requestStatus ?? '',
                          isAr: true);

                      return GestureDetector(
                        onTap: () =>
                            RequestDetailsBottomSheet.show(context, req),
                        child: Container(
                          margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      req.title,
                                      style: const TextStyle(
                                        color: AppColors.foreground,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color:
                                          statusColor.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      statusLabel,
                                      style: TextStyle(
                                          color: statusColor,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                              if (req.description != null &&
                                  req.description!.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  req.description!,
                                  style: const TextStyle(
                                      color: AppColors.foregroundMuted,
                                      fontSize: 12),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.access_time_rounded,
                                      size: 13,
                                      color: AppColors.mutedForeground),
                                  const SizedBox(width: 4),
                                  Text(
                                    AppDateFormatter.timeAgo(req.createdAt),
                                    style: const TextStyle(
                                        color: AppColors.mutedForeground,
                                        fontSize: 11),
                                  ),
                                  if (req.department != null) ...[
                                    const SizedBox(width: 12),
                                    const Icon(Icons.business_rounded,
                                        size: 13,
                                        color: AppColors.mutedForeground),
                                    const SizedBox(width: 4),
                                    Text(
                                      req.department!,
                                      style: const TextStyle(
                                          color: AppColors.mutedForeground,
                                          fontSize: 11),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createRequest),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.background,
        icon: const Icon(Icons.add_rounded),
        label: const Text('طلب جديد'),
      ),
    );
  }
}

// -- Filter Section ----------------------------------------
class _FilterSection extends StatefulWidget {
  final List<(String?, String)> statusOptions;
  final String? selectedStatus;
  final List<(String?, String)> requestTypeOptions;
  final String? selectedType;
  final List<(String?, String)> departmentOptions;
  final String? selectedDepartment;
  final ValueChanged<String?> onStatusChanged;
  final ValueChanged<String?> onTypeChanged;
  final ValueChanged<String?> onDepartmentChanged;

  const _FilterSection({
    required this.statusOptions,
    required this.selectedStatus,
    required this.requestTypeOptions,
    required this.selectedType,
    required this.departmentOptions,
    required this.selectedDepartment,
    required this.onStatusChanged,
    required this.onTypeChanged,
    required this.onDepartmentChanged,
  });

  @override
  State<_FilterSection> createState() => _FilterSectionState();
}

class _FilterSectionState extends State<_FilterSection> {
  bool _expanded = false;

  bool get _hasActiveFilters =>
      widget.selectedStatus != null ||
      widget.selectedType != null ||
      widget.selectedDepartment != null;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // -- Row 1: Status chips + expand button ----------
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: widget.statusOptions.map((o) {
                      final selected = widget.selectedStatus == o.$1;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(o.$2,
                              style: TextStyle(
                                fontSize: 12,
                                color: selected
                                    ? AppColors.background
                                    : AppColors.foreground,
                              )),
                          selected: selected,
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.spaceMid,
                          side: const BorderSide(color: AppColors.border),
                          checkmarkColor: AppColors.background,
                          onSelected: (_) => widget.onStatusChanged(o.$1),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              // More filters button
              GestureDetector(
                onTap: () => setState(() => _expanded = !_expanded),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: _hasActiveFilters
                        ? AppColors.primary.withValues(alpha: 0.15)
                        : AppColors.spaceMid,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _hasActiveFilters
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _expanded ? Icons.tune_rounded : Icons.tune_rounded,
                        size: 14,
                        color: _hasActiveFilters
                            ? AppColors.primary
                            : AppColors.mutedForeground,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'فلاتر',
                        style: TextStyle(
                          fontSize: 12,
                          color: _hasActiveFilters
                              ? AppColors.primary
                              : AppColors.mutedForeground,
                        ),
                      ),
                      if (_hasActiveFilters) ...[
                        const SizedBox(width: 4),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // -- Row 2: Department + RequestType (expandable) --
        if (_expanded) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                const Text('القسم:',
                    style: TextStyle(
                        fontSize: 11,
                        color: AppColors.mutedForeground,
                        fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: widget.departmentOptions.map((o) {
                        final selected = widget.selectedDepartment == o.$1;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: FilterChip(
                            label: Text(o.$2,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: selected
                                      ? AppColors.background
                                      : AppColors.foreground,
                                )),
                            selected: selected,
                            selectedColor: AppColors.secondary,
                            backgroundColor: AppColors.spaceMid,
                            side: const BorderSide(color: AppColors.border),
                            checkmarkColor: AppColors.background,
                            visualDensity: VisualDensity.compact,
                            onSelected: (_) => widget.onDepartmentChanged(o.$1),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                const Text('النوع:',
                    style: TextStyle(
                        fontSize: 11,
                        color: AppColors.mutedForeground,
                        fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: widget.requestTypeOptions.map((o) {
                        final selected = widget.selectedType == o.$1;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: FilterChip(
                            label: Text(o.$2,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: selected
                                      ? AppColors.background
                                      : AppColors.foreground,
                                )),
                            selected: selected,
                            selectedColor: AppColors.warning,
                            backgroundColor: AppColors.spaceMid,
                            side: const BorderSide(color: AppColors.border),
                            checkmarkColor: AppColors.background,
                            visualDensity: VisualDensity.compact,
                            onSelected: (_) => widget.onTypeChanged(o.$1),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Clear all filters
          if (_hasActiveFilters)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
              child: TextButton.icon(
                onPressed: () {
                  widget.onStatusChanged(null);
                  widget.onTypeChanged(null);
                  widget.onDepartmentChanged(null);
                },
                icon: const Icon(Icons.clear_all_rounded, size: 14),
                label:
                    const Text('مسح الفلاتر', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.error,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
        ],
        const SizedBox(height: 8),
        const Divider(color: AppColors.border, height: 1),
      ],
    );
  }
}
