import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/app_colors.dart';
import '../../models/attachment_model.dart';
import '../../models/schedule_model.dart';
import '../../providers/schedule_provider.dart';
import '../../utils/app_date_formatter.dart';
import '../../utils/link_actions.dart';
import '../../utils/status_utils.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/media_viewer.dart' as media_viewer;
import '../../widgets/common/shimmer_loading.dart';
import 'schedule_approval_bottom_sheet.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  DateTime? _selectedDay;
  String _statusFilter = 'all';

  static const _statusOptions = [
    ('all', 'الكل'),
    ('scheduled', 'مُجدول'),
    ('in_progress', 'قيد التنفيذ'),
    ('completed', 'مكتمل'),
    ('cancelled', 'ملغي'),
  ];

  bool _isOverdue(ScheduleModel s) {
    if (s.status == 'completed' || s.status == 'cancelled') return false;
    final date = DateTime.tryParse(s.scheduledDate);
    if (date == null) return false;
    return date.isBefore(DateTime.now().subtract(const Duration(days: 1)));
  }

  @override
  Widget build(BuildContext context) {
    final selectedMonth = ref.watch(selectedMonthProvider);
    final schedulesAsync = ref.watch(clientSchedulesProvider);

    final filteredAsync = schedulesAsync.whenData((all) {
      var list = all;
      if (_selectedDay != null) {
        final key = _dayKey(_selectedDay!);
        list = list.where((s) => s.scheduledDate == key).toList();
      }
      if (_statusFilter == 'overdue') {
        list = list.where(_isOverdue).toList();
      } else if (_statusFilter != 'all') {
        list = list.where((s) => s.status == _statusFilter).toList();
      }
      return list;
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('الجدولة'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.invalidate(clientSchedulesProvider);
              ref.invalidate(pendingScheduleApprovalProvider);
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.card,
        onRefresh: () async {
          ref.invalidate(clientSchedulesProvider);
          ref.invalidate(pendingScheduleApprovalProvider);
        },
        child: CustomScrollView(
          slivers: [
            // ── Pending client approval section ──────────────
            const _PendingApprovalSection(),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  _MonthNavigator(
                    selectedMonth: selectedMonth,
                    onPrev: () => ref
                            .read(selectedMonthProvider.notifier)
                            .state =
                        DateTime(selectedMonth.year, selectedMonth.month - 1),
                    onNext: () => ref
                            .read(selectedMonthProvider.notifier)
                            .state =
                        DateTime(selectedMonth.year, selectedMonth.month + 1),
                    onToday: () {
                      final now = DateTime.now();
                      ref.read(selectedMonthProvider.notifier).state =
                          DateTime(now.year, now.month);
                      setState(() => _selectedDay = now);
                    },
                  ),
                  schedulesAsync.when(
                    loading: () => const SizedBox(height: 220),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (schedules) => _MonthGrid(
                      month: selectedMonth,
                      schedules: schedules,
                      selectedDay: _selectedDay,
                      isOverdue: _isOverdue,
                      onDaySelected: (day) => setState(() {
                        _selectedDay = _selectedDay != null &&
                                _dayKey(_selectedDay!) == _dayKey(day)
                            ? null
                            : day;
                      }),
                    ),
                  ),
                  const Divider(color: AppColors.border, height: 1),
                  schedulesAsync.maybeWhen(
                    data: (all) {
                      final source = _selectedDay == null
                          ? all
                          : all
                              .where((s) =>
                                  s.scheduledDate == _dayKey(_selectedDay!))
                              .toList();
                      final total = source.length;
                      final completed =
                          source.where((s) => s.status == 'completed').length;
                      final overdue = source.where(_isOverdue).length;
                      final upcoming = source
                          .where(
                              (s) => s.status == 'scheduled' && !_isOverdue(s))
                          .length;
                      return _StatsRow(
                        total: total,
                        completed: completed,
                        overdue: overdue,
                        upcoming: upcoming,
                      );
                    },
                    orElse: () => const SizedBox.shrink(),
                  ),
                  _StatusFilterRow(
                    current: _statusFilter,
                    options: _statusOptions,
                    onChanged: (v) => setState(() => _statusFilter = v),
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
            filteredAsync.when(
              loading: () => SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, __) => const TaskCardShimmer(),
                  childCount: 3,
                ),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: AppErrorWidget(
                  message: 'تعذر تحميل الجدول',
                  onRetry: () => ref.invalidate(clientSchedulesProvider),
                ),
              ),
              data: (schedules) {
                if (schedules.isEmpty) {
                  return SliverToBoxAdapter(
                    child: EmptyStateWidget(
                      icon: Icons.event_available_outlined,
                      title: 'لا توجد مواعيد',
                      subtitle: _selectedDay != null
                          ? 'لا توجد مواعيد في هذا اليوم'
                          : 'لا توجد مواعيد في هذا الشهر',
                      action: _selectedDay != null
                          ? TextButton(
                              onPressed: () =>
                                  setState(() => _selectedDay = null),
                              child: const Text('عرض كل الشهر'),
                            )
                          : null,
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => _ScheduleCard(schedule: schedules[i]),
                      childCount: schedules.length,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

// ── Pending approval section ──────────────────────────────
class _PendingApprovalSection extends ConsumerWidget {
  const _PendingApprovalSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(pendingScheduleApprovalProvider);

    return pendingAsync.maybeWhen(
      data: (pending) {
        if (pending.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: AppColors.warning.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.pending_actions_rounded,
                              size: 13, color: AppColors.warning),
                          const SizedBox(width: 5),
                          Text(
                            'تحتاج موافقتك (${pending.length})',
                            style: const TextStyle(
                              color: AppColors.warning,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...pending.map((s) => _PendingApprovalCard(schedule: s)),
                const Divider(color: AppColors.border, height: 20),
              ],
            ),
          ),
        );
      },
      orElse: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
    );
  }
}

class _PendingApprovalCard extends StatelessWidget {
  final ScheduleModel schedule;
  const _PendingApprovalCard({required this.schedule});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.event_rounded, size: 18, color: AppColors.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  schedule.title,
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  AppDateFormatter.formatIso(schedule.scheduledDate),
                  style: const TextStyle(
                      color: AppColors.mutedForeground, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => ScheduleApprovalBottomSheet(schedule: schedule),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.primaryForeground,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('مراجعة', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

// ── Month navigator ───────────────────────────────────────
class _MonthNavigator extends StatelessWidget {
  final DateTime selectedMonth;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onToday;

  const _MonthNavigator({
    required this.selectedMonth,
    required this.onPrev,
    required this.onNext,
    required this.onToday,
  });

  @override
  Widget build(BuildContext context) {
    const months = [
      '',
      'يناير',
      'فبراير',
      'مارس',
      'إبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_right_rounded,
                color: AppColors.foreground),
            onPressed: onPrev,
          ),
          Expanded(
            child: Text(
              '${months[selectedMonth.month]} ${selectedMonth.year}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.foreground,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            onPressed: onToday,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('اليوم', style: TextStyle(fontSize: 12)),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded,
                color: AppColors.foreground),
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

// ── Full month grid ───────────────────────────────────────
class _MonthGrid extends StatelessWidget {
  final DateTime month;
  final List<ScheduleModel> schedules;
  final DateTime? selectedDay;
  final bool Function(ScheduleModel) isOverdue;
  final ValueChanged<DateTime> onDaySelected;

  const _MonthGrid({
    required this.month,
    required this.schedules,
    required this.selectedDay,
    required this.isOverdue,
    required this.onDaySelected,
  });

  static const _weekdays = ['س', 'أ', 'إ', 'ث', 'ر', 'خ', 'ج'];

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final today = DateTime.now();
    final satOffset = (firstDay.weekday == 6) ? 0 : firstDay.weekday + 1;

    final Map<int, List<Color>> dotsByDay = {};
    for (final s in schedules) {
      final date = DateTime.tryParse(s.scheduledDate);
      if (date == null ||
          date.month != month.month ||
          date.year != month.year) {
        continue;
      }
      final color = isOverdue(s)
          ? const Color(0xFFEF4444)
          : StatusUtils.scheduleStatusColor(s.status);
      dotsByDay.putIfAbsent(date.day, () => []).add(color);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Column(
        children: [
          Row(
            children: _weekdays
                .map((d) => Expanded(
                      child: Center(
                        child: Text(
                          d,
                          style: const TextStyle(
                            color: AppColors.mutedForeground,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 4),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 0.85,
            ),
            itemCount: satOffset + daysInMonth,
            itemBuilder: (_, i) {
              if (i < satOffset) return const SizedBox.shrink();
              final dayNum = i - satOffset + 1;
              final day = DateTime(month.year, month.month, dayNum);
              final isSelected = selectedDay != null &&
                  selectedDay!.day == dayNum &&
                  selectedDay!.month == month.month &&
                  selectedDay!.year == month.year;
              final isToday = day.day == today.day &&
                  day.month == today.month &&
                  day.year == today.year;
              final dots = dotsByDay[dayNum] ?? [];

              return GestureDetector(
                onTap: () => onDaySelected(day),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : isToday
                            ? AppColors.spaceMid
                            : AppColors.card,
                    borderRadius: BorderRadius.circular(8),
                    border: isToday && !isSelected
                        ? Border.all(
                            color: AppColors.primary.withValues(alpha: 0.5))
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNum',
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.primaryForeground
                              : isToday
                                  ? AppColors.primary
                                  : AppColors.foreground,
                          fontSize: 12,
                          fontWeight: isToday || isSelected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                      if (dots.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: dots
                                .take(3)
                                .map((c) => Container(
                                      width: 4,
                                      height: 4,
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 1),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppColors.primaryForeground
                                            : c,
                                        shape: BoxShape.circle,
                                      ),
                                    ))
                                .toList(),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ── Stats row ─────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final int total;
  final int completed;
  final int overdue;
  final int upcoming;

  const _StatsRow({
    required this.total,
    required this.completed,
    required this.overdue,
    required this.upcoming,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _StatChip(label: 'الكل', count: total, color: AppColors.primary),
          const SizedBox(width: 6),
          _StatChip(
              label: 'مكتمل', count: completed, color: const Color(0xFF22C55E)),
          const SizedBox(width: 6),
          _StatChip(
              label: 'متأخر', count: overdue, color: const Color(0xFFEF4444)),
          const SizedBox(width: 6),
          _StatChip(
              label: 'قادم', count: upcoming, color: const Color(0xFF38BDF8)),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatChip(
      {required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Status filter chips ───────────────────────────────────
class _StatusFilterRow extends StatelessWidget {
  final String current;
  final List<(String, String)> options;
  final ValueChanged<String> onChanged;

  const _StatusFilterRow({
    required this.current,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemCount: options.length,
        itemBuilder: (_, i) {
          final (value, label) = options[i];
          final isActive = current == value;
          return GestureDetector(
            onTap: () => onChanged(value),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isActive ? AppColors.primary : AppColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: isActive
                      ? AppColors.primaryForeground
                      : AppColors.mutedForeground,
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Schedule card ─────────────────────────────────────────
class _ScheduleCard extends StatelessWidget {
  final ScheduleModel schedule;

  const _ScheduleCard({required this.schedule});

  bool get _isOverdue {
    if (schedule.status == 'completed' || schedule.status == 'cancelled') {
      return false;
    }
    final date = DateTime.tryParse(schedule.scheduledDate);
    if (date == null) return false;
    return date.isBefore(DateTime.now().subtract(const Duration(days: 1)));
  }

  @override
  Widget build(BuildContext context) {
    final isOverdue = _isOverdue;
    final statusColor = isOverdue
        ? const Color(0xFFEF4444)
        : StatusUtils.scheduleStatusColor(schedule.status);
    final statusLabel = isOverdue
        ? 'متأخر'
        : StatusUtils.scheduleStatusLabel(schedule.status, isAr: true);
    final approvalStatus = schedule.clientApprovalStatus;

    final borderColor = isOverdue
        ? const Color(0xFFEF4444).withValues(alpha: 0.4)
        : schedule.status == 'completed'
            ? const Color(0xFF22C55E).withValues(alpha: 0.3)
            : schedule.status == 'in_progress'
                ? const Color(0xFFFACC15).withValues(alpha: 0.3)
                : AppColors.border;

    return GestureDetector(
      onTap: () => _ScheduleDetailsBottomSheet.show(context, schedule),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 3,
                child: ColoredBox(color: statusColor),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            schedule.title,
                            style: const TextStyle(
                              color: AppColors.foreground,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                statusLabel,
                                style: TextStyle(
                                    color: statusColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                            if (approvalStatus !=
                                ClientApprovalStatus.notRequired) ...[
                              const SizedBox(height: 4),
                              _ClientApprovalBadge(status: approvalStatus),
                            ],
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _TypeBadge(type: schedule.scheduleType),
                        const SizedBox(width: 8),
                        if (schedule.companyName.isNotEmpty) ...[
                          const Icon(Icons.business_rounded,
                              size: 12, color: AppColors.mutedForeground),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              schedule.companyName,
                              style: const TextStyle(
                                  color: AppColors.mutedForeground,
                                  fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded,
                            size: 12, color: AppColors.mutedForeground),
                        const SizedBox(width: 4),
                        Text(
                          AppDateFormatter.formatIso(schedule.scheduledDate),
                          style: const TextStyle(
                              color: AppColors.mutedForeground, fontSize: 12),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.access_time_rounded,
                            size: 12, color: AppColors.mutedForeground),
                        const SizedBox(width: 4),
                        Text(
                          schedule.endTime != null
                              ? '${schedule.startTime} — ${schedule.endTime}'
                              : schedule.startTime,
                          style: const TextStyle(
                              color: AppColors.mutedForeground, fontSize: 12),
                        ),
                      ],
                    ),
                    if (schedule.location != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 12, color: AppColors.mutedForeground),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              schedule.location!,
                              style: const TextStyle(
                                  color: AppColors.mutedForeground,
                                  fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (schedule.notes != null &&
                        schedule.notes!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        schedule.notes!,
                        style: const TextStyle(
                            color: AppColors.foregroundMuted, fontSize: 12),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'اضغط لعرض التفاصيل',
                          style:
                              TextStyle(color: AppColors.primary, fontSize: 11),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward_ios_rounded,
                            size: 10, color: AppColors.primary),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Schedule type badge ───────────────────────────────────
class _TypeBadge extends StatelessWidget {
  final String type;
  const _TypeBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    final isReels = type == 'reels';
    final color = isReels ? const Color(0xFF9333EA) : const Color(0xFF3B82F6);
    final label = isReels ? '🎬 ريلز' : '📝 بوست';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style:
            TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _ClientApprovalBadge extends StatelessWidget {
  final ClientApprovalStatus status;

  const _ClientApprovalBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    if (status == ClientApprovalStatus.notRequired) {
      return const SizedBox.shrink();
    }

    final (label, color) = switch (status) {
      ClientApprovalStatus.pending => ('بانتظار موافقتك', AppColors.warning),
      ClientApprovalStatus.approved => ('تمت الموافقة', AppColors.success),
      ClientApprovalStatus.rejected => ('تم الرفض', AppColors.error),
      ClientApprovalStatus.notRequired => (
          'لا يحتاج موافقة',
          AppColors.mutedForeground
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

AttachmentModel _scheduleMediaAttachment(String url) {
  final uri = Uri.tryParse(url);
  final fileName = uri?.pathSegments.isNotEmpty == true
      ? Uri.decodeComponent(uri!.pathSegments.last)
      : 'media_${url.hashCode}';

  return AttachmentModel(
    id: url.hashCode.toString(),
    fileUrl: url,
    fileName: fileName,
    createdAt: DateTime.now(),
  );
}

class _ScheduleMediaTile extends StatelessWidget {
  final AttachmentModel attachment;
  final VoidCallback onTap;

  const _ScheduleMediaTile({
    required this.attachment,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isVideo = attachment.isVideo;
    final isImage = attachment.isImage;

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (isImage)
              Image.network(
                attachment.fileUrl,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const _ScheduleMediaFallback(
                  isVideo: false,
                ),
              )
            else
              _ScheduleMediaFallback(isVideo: isVideo),
            if (isVideo)
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ScheduleMediaFallback extends StatelessWidget {
  final bool isVideo;

  const _ScheduleMediaFallback({required this.isVideo});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      color: AppColors.spaceMid,
      child: Icon(
        isVideo ? Icons.videocam_rounded : Icons.broken_image_outlined,
        color: AppColors.mutedForeground,
      ),
    );
  }
}

// ── Schedule Details Bottom Sheet ─────────────────────────
class _ScheduleDetailsBottomSheet extends StatelessWidget {
  final ScheduleModel schedule;
  final BuildContext parentContext;

  const _ScheduleDetailsBottomSheet({
    required this.schedule,
    required this.parentContext,
  });

  static void show(BuildContext context, ScheduleModel schedule) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.spaceDeep,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ScheduleDetailsBottomSheet(
        schedule: schedule,
        parentContext: context,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOverdue = schedule.status != 'completed' &&
        schedule.status != 'cancelled' &&
        (DateTime.tryParse(schedule.scheduledDate)
                ?.isBefore(DateTime.now().subtract(const Duration(days: 1))) ??
            false);
    final statusColor = isOverdue
        ? const Color(0xFFEF4444)
        : StatusUtils.scheduleStatusColor(schedule.status);
    final statusLabel = isOverdue
        ? 'متأخر'
        : StatusUtils.scheduleStatusLabel(schedule.status, isAr: true);
    final mediaItems =
        schedule.images.map(_scheduleMediaAttachment).toList(growable: false);
    final imageItems =
        mediaItems.where((m) => m.isImage).toList(growable: false);

    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, scrollCtrl) => ListView(
        controller: scrollCtrl,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  schedule.title,
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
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
                  const SizedBox(height: 4),
                  _TypeBadge(type: schedule.scheduleType),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          _DetailRow(
            icon: Icons.calendar_today_rounded,
            label: 'التاريخ',
            value: AppDateFormatter.formatIso(schedule.scheduledDate),
          ),
          _DetailRow(
            icon: Icons.access_time_rounded,
            label: 'الوقت',
            value: schedule.endTime != null
                ? '${schedule.startTime} — ${schedule.endTime}'
                : schedule.startTime,
          ),
          if (schedule.companyName.isNotEmpty)
            _DetailRow(
              icon: Icons.business_rounded,
              label: 'الشركة',
              value: schedule.companyName,
            ),
          if (schedule.location != null)
            _DetailRow(
              icon: Icons.location_on_outlined,
              label: 'الموقع',
              value: schedule.location!,
              onTap: () => _openMaps(schedule.location!),
            ),
          _DetailRow(
            icon: Icons.category_outlined,
            label: 'النوع',
            value: _scheduleTypeLabel(schedule.scheduleType),
          ),
          _DetailRow(
            icon: Icons.domain_outlined,
            label: 'القسم',
            value: schedule.department,
          ),
          if (schedule.description != null &&
              schedule.description!.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'الوصف',
              style: TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              schedule.description!,
              style: const TextStyle(color: AppColors.foreground, fontSize: 13),
            ),
          ],
          if (schedule.notes != null && schedule.notes!.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'ملاحظات',
              style: TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.spaceMid,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                schedule.notes!,
                style:
                    const TextStyle(color: AppColors.foreground, fontSize: 13),
              ),
            ),
          ],
          if (schedule.clientApprovalStatus !=
              ClientApprovalStatus.notRequired) ...[
            const SizedBox(height: 16),
            _ClientApprovalSection(
              schedule: schedule,
              parentContext: parentContext,
            ),
          ],
          if (schedule.links.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'الروابط',
              style: TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            ...schedule.links.map((link) {
              final url = link['url'] as String? ?? '';
              final label = link['label'] as String? ?? url;
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: InkWell(
                  onTap: () => showLinkActions(context, url, title: label),
                  child: Row(
                    children: [
                      const Icon(Icons.link_rounded,
                          size: 14, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          label,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            decoration: TextDecoration.underline,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
          if (mediaItems.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'الوسائط',
              style: TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: mediaItems.length,
                itemBuilder: (_, i) {
                  final media = mediaItems[i];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _ScheduleMediaTile(
                      attachment: media,
                      onTap: () {
                        if (media.isImage) {
                          final initialIndex = imageItems.indexWhere(
                            (image) => image.fileUrl == media.fileUrl,
                          );
                          media_viewer.openImageGallery(
                            context,
                            images: imageItems,
                            initialIndex: initialIndex < 0 ? 0 : initialIndex,
                          );
                          return;
                        }
                        if (media.isVideo) {
                          media_viewer.openVideoPlayer(
                            context,
                            videoUrl: media.fileUrl,
                          );
                          return;
                        }
                        showLinkActions(context, media.fileUrl);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _scheduleTypeLabel(String type) => switch (type) {
        'reels' => 'ريلز',
        'post' => 'بوست',
        'shoot' => 'تصوير',
        'meeting' => 'اجتماع',
        'delivery' => 'تسليم',
        _ => type,
      };

  Future<void> _openMaps(String location) async {
    final encoded = Uri.encodeComponent(location);
    final uri = Uri.parse('https://maps.google.com/?q=$encoded');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}

// ── Client approval status section ────────────────────────
class _ClientApprovalSection extends StatelessWidget {
  final ScheduleModel schedule;
  final BuildContext parentContext;

  const _ClientApprovalSection({
    required this.schedule,
    required this.parentContext,
  });

  @override
  Widget build(BuildContext context) {
    final status = schedule.clientApprovalStatus;
    final (color, label, icon) = switch (status) {
      ClientApprovalStatus.approved => (
          AppColors.success,
          'وافق العميل',
          Icons.check_circle_rounded,
        ),
      ClientApprovalStatus.rejected => (
          AppColors.error,
          'رفض العميل',
          Icons.cancel_rounded,
        ),
      ClientApprovalStatus.notRequired => (
          AppColors.mutedForeground,
          'لا يحتاج موافقة',
          Icons.info_outline_rounded,
        ),
      ClientApprovalStatus.pending => (
          AppColors.primary,
          'في انتظار موافقة العميل',
          Icons.hourglass_top_rounded,
        ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                    color: color, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        if (status == ClientApprovalStatus.pending) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                Future.microtask(() {
                  if (!parentContext.mounted) return;
                  showModalBottomSheet(
                    context: parentContext,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => ScheduleApprovalBottomSheet(
                      schedule: schedule,
                    ),
                  );
                });
              },
              icon: const Icon(Icons.rate_review_rounded, size: 16),
              label: const Text('مراجعة الجدولة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.primaryForeground,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
        if (status == ClientApprovalStatus.rejected &&
            schedule.clientRejectionReason != null) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'سبب الرفض',
                  style: TextStyle(
                    color: AppColors.error,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  schedule.clientRejectionReason!,
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ── Detail row helper ─────────────────────────────────────
class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 15, color: AppColors.primary),
            const SizedBox(width: 8),
            SizedBox(
              width: 64,
              child: Text(
                label,
                style: const TextStyle(
                    color: AppColors.mutedForeground, fontSize: 12),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: TextStyle(
                  color:
                      onTap != null ? AppColors.primary : AppColors.foreground,
                  fontSize: 13,
                  decoration: onTap != null ? TextDecoration.underline : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
