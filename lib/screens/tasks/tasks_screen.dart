import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../config/app_constants.dart';
import '../../providers/task_provider.dart';
import '../../services/task_service.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/task/task_card.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  TaskFilters _filters = const TaskFilters();
  int _page = 1;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _applyFilter(TaskFilters filters) {
    setState(() {
      _filters = filters;
      _page = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(taskStatsProvider);
    final tasksAsync = ref.watch(
      taskListProvider(TaskListParams(filters: _filters, page: _page)),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('المهام'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.invalidate(taskStatsProvider);
              ref.invalidate(taskListProvider(
                  TaskListParams(filters: _filters, page: _page)));
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Stats row ────────────────────────────────
          statsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: StatsRowShimmer(count: 4),
            ),
            error: (_, __) => const SizedBox.shrink(),
            data: (stats) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: StatsCard(
                      label: 'الإجمالي',
                      value: stats.total,
                      color: AppColors.mutedForeground,
                      icon: Icons.layers_rounded,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: StatsCard(
                      label: 'قيد التنفيذ',
                      value: stats.inProgress,
                      color: AppColors.warning,
                      icon: Icons.autorenew_rounded,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: StatsCard(
                      label: 'مكتملة',
                      value: stats.completedOrApproved,
                      color: AppColors.success,
                      icon: Icons.check_circle_outline_rounded,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: StatsCard(
                      label: 'متأخرة',
                      value: stats.overdue,
                      color: AppColors.error,
                      icon: Icons.warning_amber_rounded,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Filters bar ───────────────────────────────
          _FiltersBar(
            filters: _filters,
            searchCtrl: _searchCtrl,
            onChanged: _applyFilter,
          ),

          const Divider(color: AppColors.border, height: 1),

          // ── Tasks list ────────────────────────────────
          Expanded(
            child: tasksAsync.when(
              loading: () => ListView.builder(
                itemCount: 5,
                itemBuilder: (_, __) => const TaskCardShimmer(),
              ),
              error: (e, _) => AppErrorWidget(
                message: 'تعذر تحميل المهام',
                onRetry: () => ref.invalidate(taskListProvider(
                    TaskListParams(filters: _filters, page: _page))),
              ),
              data: (result) {
                if (result.tasks.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.task_outlined,
                    title: 'لا توجد مهام',
                    subtitle: _filters == const TaskFilters()
                        ? 'لا توجد مهام حالياً'
                        : 'لا توجد نتائج مطابقة — جرب تغيير الفلاتر',
                  );
                }

                final totalPages =
                    (result.totalCount / AppConstants.defaultPageSize).ceil();

                return Column(
                  children: [
                    Expanded(
                      child: RefreshIndicator(
                        color: AppColors.primary,
                        backgroundColor: AppColors.card,
                        onRefresh: () async {
                          ref.invalidate(taskListProvider(
                              TaskListParams(filters: _filters, page: _page)));
                          ref.invalidate(taskStatsProvider);
                        },
                        child: ListView.builder(
                          itemCount: result.tasks.length,
                          padding: const EdgeInsets.only(top: 8, bottom: 8),
                          itemBuilder: (ctx, i) {
                            final task = result.tasks[i];
                            return TaskCard(
                              task: task,
                              onTap: () => context.go('/tasks/${task.id}'),
                            );
                          },
                        ),
                      ),
                    ),
                    if (totalPages > 1)
                      _Pagination(
                        currentPage: _page,
                        totalPages: totalPages,
                        totalCount: result.totalCount,
                        onPageChanged: (p) => setState(() => _page = p),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Filters bar ────────────────────────────────────────────
class _FiltersBar extends StatefulWidget {
  final TaskFilters filters;
  final TextEditingController searchCtrl;
  final ValueChanged<TaskFilters> onChanged;

  const _FiltersBar({
    required this.filters,
    required this.searchCtrl,
    required this.onChanged,
  });

  @override
  State<_FiltersBar> createState() => _FiltersBarState();
}

class _FiltersBarState extends State<_FiltersBar> {
  static const _statuses = [
    (null, 'الكل'),
    ('in_progress', 'قيد التنفيذ'),
    ('review', 'مراجعة داخلية'),
    ('client_review', 'بانتظار موافقتك'),
    ('client_revision', 'تحتاج تعديل'),
    ('completed', 'مكتملة'),
    ('approved', 'معتمدة'),
  ];

  static const _departments = [
    (null, 'كل الأقسام'),
    ('photography', 'Photography'),
    ('content', 'Content'),
  ];

  static const _types = [
    (null, 'كل الأنواع'),
    ('video', 'فيديو'),
    ('photo', 'تصوير'),
    ('editing', 'مونتاج'),
    ('content', 'محتوى'),
    ('general', 'عام'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: TextField(
            controller: widget.searchCtrl,
            style: const TextStyle(color: AppColors.foreground, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'بحث بالعنوان...',
              hintStyle: const TextStyle(
                  color: AppColors.mutedForeground, fontSize: 13),
              prefixIcon: const Icon(Icons.search_rounded,
                  size: 18, color: AppColors.mutedForeground),
              suffixIcon: widget.searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded,
                          size: 16, color: AppColors.mutedForeground),
                      onPressed: () {
                        widget.searchCtrl.clear();
                        widget.onChanged(
                            widget.filters.copyWith(clearSearch: true));
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppColors.spaceMid,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
            onSubmitted: (val) =>
                widget.onChanged(widget.filters.copyWith(search: val.trim())),
          ),
        ),
        // Dropdowns row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: Row(
            children: [
              _DropdownChip<String?>(
                value: widget.filters.status,
                items: _statuses,
                onChanged: (v) =>
                    widget.onChanged(widget.filters.copyWith(status: v)),
              ),
              const SizedBox(width: 8),
              _DropdownChip<String?>(
                value: widget.filters.department,
                items: _departments,
                onChanged: (v) =>
                    widget.onChanged(widget.filters.copyWith(department: v)),
              ),
              const SizedBox(width: 8),
              _DropdownChip<String?>(
                value: widget.filters.taskType,
                items: _types,
                onChanged: (v) =>
                    widget.onChanged(widget.filters.copyWith(taskType: v)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DropdownChip<T> extends StatelessWidget {
  final T value;
  final List<(T, String)> items;
  final ValueChanged<T> onChanged;

  const _DropdownChip({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final label =
        items.firstWhere((e) => e.$1 == value, orElse: () => items.first).$2;
    final isActive = value != null;

    return GestureDetector(
      onTap: () async {
        final result = await showModalBottomSheet<T>(
          context: context,
          backgroundColor: AppColors.spaceDeep,
          builder: (_) => ListView(
            shrinkWrap: true,
            children: [
              ...items.map(
                (e) => ListTile(
                  title: Text(e.$2,
                      style: const TextStyle(
                          color: AppColors.foreground, fontSize: 14)),
                  trailing: e.$1 == value
                      ? const Icon(Icons.check_rounded,
                          color: AppColors.primary)
                      : null,
                  onTap: () => Navigator.pop(context, e.$1),
                ),
              ),
            ],
          ),
        );
        if (result is T) onChanged(result);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.primary.withValues(alpha: 0.15)
              : AppColors.spaceMid,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? AppColors.primary.withValues(alpha: 0.5)
                : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isActive ? AppColors.primary : AppColors.foreground,
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.expand_more_rounded,
                size: 14,
                color:
                    isActive ? AppColors.primary : AppColors.mutedForeground),
          ],
        ),
      ),
    );
  }
}

// ── Pagination ────────────────────────────────────────────
class _Pagination extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final int totalCount;
  final ValueChanged<int> onPageChanged;

  const _Pagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalCount,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: AppColors.spaceDeep,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'الإجمالي: $totalCount',
            style:
                const TextStyle(color: AppColors.mutedForeground, fontSize: 12),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded,
                    color: AppColors.foreground),
                onPressed: currentPage > 1
                    ? () => onPageChanged(currentPage - 1)
                    : null,
                iconSize: 20,
              ),
              Text(
                '$currentPage / $totalPages',
                style: const TextStyle(
                    color: AppColors.foreground,
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded,
                    color: AppColors.foreground),
                onPressed: currentPage < totalPages
                    ? () => onPageChanged(currentPage + 1)
                    : null,
                iconSize: 20,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Extension to copyWith TaskFilters ─────────────────────
class _Keep {
  const _Keep();
}

extension TaskFiltersCopy on TaskFilters {
  TaskFilters copyWith({
    Object? status = const _Keep(),
    Object? department = const _Keep(),
    Object? taskType = const _Keep(),
    String? search,
    bool clearSearch = false,
  }) {
    return TaskFilters(
      status: status is _Keep ? this.status : status as String?,
      department: department is _Keep ? this.department : department as String?,
      taskType: taskType is _Keep ? this.taskType : taskType as String?,
      search: clearSearch ? null : (search ?? this.search),
      dateFrom: dateFrom,
      dateTo: dateTo,
    );
  }
}
