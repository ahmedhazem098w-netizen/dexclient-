import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/app_colors.dart';
import '../../config/app_constants.dart';
import '../../models/task_model.dart';
import '../../providers/task_provider.dart';
import '../../utils/app_date_formatter.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/task/task_status_badge.dart';
import '../../widgets/task/task_type_badge.dart';

class TaskReviewBottomSheet extends ConsumerStatefulWidget {
  final TaskModel task;
  final bool initialShowRevision;

  const TaskReviewBottomSheet({
    super.key,
    required this.task,
    this.initialShowRevision = false,
  });

  @override
  ConsumerState<TaskReviewBottomSheet> createState() =>
      _TaskReviewBottomSheetState();
}

class _TaskReviewBottomSheetState extends ConsumerState<TaskReviewBottomSheet> {
  bool _showRevisionField = false;
  final _revisionCtrl = TextEditingController();
  final _feedbackCtrl = TextEditingController();
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _showRevisionField = widget.initialShowRevision;
  }

  @override
  void dispose() {
    _revisionCtrl.dispose();
    _feedbackCtrl.dispose();
    super.dispose();
  }

  Future<void> _approve() async {
    final confirmed = await _confirm(
      'تأكيد الموافقة',
      'هل تريد الموافقة على المهمة "${widget.task.title}"؟',
    );
    if (!confirmed) return;

    await ref.read(approveTaskProvider.notifier).approve(widget.task.id,
        feedback: _feedbackCtrl.text.trim().isEmpty
            ? null
            : _feedbackCtrl.text.trim());

    if (!mounted) return;
    final state = ref.read(approveTaskProvider);
    if (!state.hasError) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تمت الموافقة على المهمة بنجاح ✅'),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ: ${state.error}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _reject() async {
    final notes = _revisionCtrl.text.trim();
    if (notes.length < AppConstants.minRevisionNotesLength) {
      setState(() {
        _validationError =
            'ملاحظات التعديل يجب أن تكون ${AppConstants.minRevisionNotesLength} أحرف على الأقل';
      });
      return;
    }
    setState(() => _validationError = null);

    final confirmed = await _confirm(
      'تأكيد طلب التعديل',
      'هل تريد طلب تعديل على المهمة "${widget.task.title}"؟',
    );
    if (!confirmed) return;

    await ref.read(rejectTaskProvider.notifier).reject(widget.task.id, notes);

    if (!mounted) return;
    final state = ref.read(rejectTaskProvider);
    if (!state.hasError) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إرسال طلب التعديل'),
          backgroundColor: AppColors.warning,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ: ${state.error}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<bool> _confirm(String title, String message) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.spaceDeep,
        title: Text(title, style: const TextStyle(color: AppColors.foreground)),
        content: Text(message,
            style: const TextStyle(color: AppColors.foregroundMuted)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء',
                style: TextStyle(color: AppColors.mutedForeground)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.primaryForeground,
            ),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final approveState = ref.watch(approveTaskProvider);
    final rejectState = ref.watch(rejectTaskProvider);
    final isLoading = approveState.isLoading || rejectState.isLoading;

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (ctx, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: AppColors.spaceDeep,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // drag handle
            Container(
              margin: const EdgeInsets.only(top: 10, bottom: 4),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // scrollable content
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  // Title
                  Text(
                    widget.task.title,
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: [
                      TaskStatusBadge(status: widget.task.status),
                      if (widget.task.taskType != null)
                        TaskTypeBadge(type: widget.task.taskType!),
                      PriorityBadge(priority: widget.task.priority),
                    ],
                  ),
                  if (widget.task.description != null &&
                      widget.task.description!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      widget.task.description!,
                      style: const TextStyle(
                          color: AppColors.foregroundMuted, fontSize: 14),
                    ),
                  ],
                  if (widget.task.deadline != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded,
                            size: 14, color: AppColors.mutedForeground),
                        const SizedBox(width: 6),
                        Text(
                          'الموعد النهائي: ${AppDateFormatter.formatIso(widget.task.deadline)}',
                          style: const TextStyle(
                              color: AppColors.mutedForeground, fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                  const Divider(color: AppColors.border, height: 24),

                  // Optional feedback on approval
                  if (!_showRevisionField) ...[
                    const Text(
                      'ملاحظات (اختياري)',
                      style: TextStyle(
                          color: AppColors.foreground,
                          fontSize: 13,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _feedbackCtrl,
                      maxLines: 3,
                      style: const TextStyle(
                          color: AppColors.foreground, fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'أضف ملاحظاتك للفريق...',
                        hintStyle: const TextStyle(
                            color: AppColors.mutedForeground, fontSize: 13),
                        filled: true,
                        fillColor: AppColors.spaceMid,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                      ),
                    ),
                  ],

                  // Revision notes field
                  if (_showRevisionField) ...[
                    const Text(
                      'ملاحظات التعديل *',
                      style: TextStyle(
                          color: AppColors.foreground,
                          fontSize: 13,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _revisionCtrl,
                      maxLines: 4,
                      style: const TextStyle(
                          color: AppColors.foreground, fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'اكتب ملاحظاتك بالتفصيل...',
                        hintStyle: const TextStyle(
                            color: AppColors.mutedForeground, fontSize: 13),
                        filled: true,
                        fillColor: AppColors.spaceMid,
                        errorText: _validationError,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.error),
                        ),
                      ),
                      onChanged: (_) {
                        if (_validationError != null) {
                          setState(() => _validationError = null);
                        }
                      },
                    ),
                  ],

                  const SizedBox(height: 20),

                  // Action buttons
                  if (isLoading)
                    const LoadingWidget(message: 'جاري الإرسال...')
                  else if (!_showRevisionField)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                setState(() => _showRevisionField = true),
                            icon: const Icon(Icons.redo_rounded, size: 18),
                            label: const Text('طلب تعديل'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.error,
                              side: const BorderSide(color: AppColors.error),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _approve,
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: const Text('موافقة'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.success,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setState(() {
                              _showRevisionField = false;
                              _validationError = null;
                            }),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.mutedForeground,
                              side: const BorderSide(
                                  color: AppColors.mutedForeground),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text('رجوع'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _reject,
                            icon: const Icon(Icons.send_rounded, size: 18),
                            label: const Text('إرسال التعديل'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.warning,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
