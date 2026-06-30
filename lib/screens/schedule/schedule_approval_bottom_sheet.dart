import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/app_colors.dart';
import '../../config/app_constants.dart';
import '../../models/schedule_model.dart';
import '../../providers/schedule_provider.dart';
import '../../utils/app_date_formatter.dart';

class ScheduleApprovalBottomSheet extends ConsumerStatefulWidget {
  final ScheduleModel schedule;

  const ScheduleApprovalBottomSheet({super.key, required this.schedule});

  @override
  ConsumerState<ScheduleApprovalBottomSheet> createState() =>
      _ScheduleApprovalBottomSheetState();
}

class _ScheduleApprovalBottomSheetState
    extends ConsumerState<ScheduleApprovalBottomSheet> {
  bool _showRejectField = false;
  final _reasonCtrl = TextEditingController();
  String? _validationError;
  bool _isLoading = false;

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _approve() async {
    final confirmed = await _confirm(
      'تأكيد الموافقة',
      'هل تريد الموافقة على الجدولة "${widget.schedule.title}"؟',
    );
    if (!confirmed) return;

    setState(() => _isLoading = true);
    try {
      await ref
          .read(scheduleServiceProvider)
          .approveSchedule(widget.schedule.id);

      ref.invalidate(pendingScheduleApprovalProvider);
      ref.invalidate(clientSchedulesProvider);

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تمت الموافقة على الجدولة بنجاح ✅'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('Schedule approve failed: $e');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_errorMessage(e)),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _reject() async {
    final reason = _reasonCtrl.text.trim();
    if (reason.length < AppConstants.minScheduleRejectionReasonLength) {
      setState(
        () => _validationError =
            'يجب كتابة سبب الرفض (${AppConstants.minScheduleRejectionReasonLength} أحرف على الأقل)',
      );
      return;
    }
    if (reason.length > AppConstants.maxScheduleRejectionReasonLength) {
      setState(
        () => _validationError =
            'سبب الرفض يجب ألا يتجاوز ${AppConstants.maxScheduleRejectionReasonLength} حرف',
      );
      return;
    }
    setState(() => _validationError = null);

    final confirmed = await _confirm(
      'تأكيد الرفض',
      'هل تريد رفض الجدولة "${widget.schedule.title}"؟',
    );
    if (!confirmed) return;

    setState(() => _isLoading = true);
    try {
      await ref
          .read(scheduleServiceProvider)
          .rejectSchedule(widget.schedule.id, reason);

      ref.invalidate(pendingScheduleApprovalProvider);
      ref.invalidate(clientSchedulesProvider);

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إرسال الرفض وسيظهر السبب للفريق'),
          backgroundColor: AppColors.warning,
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('Schedule reject failed: $e');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_errorMessage(e)),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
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

  String _errorMessage(Object error) {
    final text = error.toString();
    if (text.contains('schedule_not_pending_or_not_authorized')) {
      return 'تمت معالجة هذه الجدولة مسبقاً أو لا تملك صلاحية عليها';
    }
    if (text.contains('schedule_rejection_reason_too_short')) {
      return 'سبب الرفض يجب أن يكون ${AppConstants.minScheduleRejectionReasonLength} أحرف على الأقل';
    }
    if (text.contains('schedule_rejection_reason_too_long')) {
      return 'سبب الرفض يجب ألا يتجاوز ${AppConstants.maxScheduleRejectionReasonLength} حرف';
    }
    if (text.contains('invalid_schedule_decision')) {
      return 'قرار الجدولة غير صحيح';
    }
    if (text.contains('client_not_found')) {
      return 'لم يتم العثور على بيانات العميل';
    }
    return 'حدث خطأ: $error';
  }

  @override
  Widget build(BuildContext context) {
    final schedule = widget.schedule;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (ctx, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: AppColors.spaceDeep,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Drag handle
            Container(
              margin: const EdgeInsets.only(top: 10, bottom: 4),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  // Title
                  Text(
                    schedule.title,
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Details chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _chip(
                        Icons.calendar_today_rounded,
                        AppDateFormatter.formatIso(schedule.scheduledDate),
                        AppColors.spaceBright,
                      ),
                      _chip(
                        Icons.access_time_rounded,
                        schedule.startTime.length >= 5
                            ? schedule.startTime.substring(0, 5)
                            : schedule.startTime,
                        AppColors.mutedForeground,
                      ),
                      if (schedule.location != null &&
                          schedule.location!.isNotEmpty)
                        _chip(
                          Icons.location_on_rounded,
                          schedule.location!,
                          AppColors.mutedForeground,
                        ),
                      _chip(
                        schedule.department == 'photography'
                            ? Icons.camera_alt_rounded
                            : Icons.article_rounded,
                        schedule.department == 'photography'
                            ? 'تصوير'
                            : 'محتوى',
                        AppColors.amber,
                      ),
                    ],
                  ),

                  // Description
                  if (schedule.description != null &&
                      schedule.description!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.spaceMid.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border, width: 0.5),
                      ),
                      child: Text(
                        schedule.description!,
                        style: const TextStyle(
                          color: AppColors.foregroundMuted,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                  const Divider(color: AppColors.border, height: 1),
                  const SizedBox(height: 20),

                  // Approve button
                  if (!_showRejectField)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _approve,
                        icon: _isLoading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primaryForeground,
                                ),
                              )
                            : const Icon(Icons.check_circle_rounded),
                        label: const Text('موافقة على الجدولة'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 10),

                  // Reject section
                  if (!_showRejectField)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _isLoading
                            ? null
                            : () => setState(() => _showRejectField = true),
                        icon: const Icon(Icons.cancel_rounded),
                        label: const Text('رفض الجدولة'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                  if (_showRejectField) ...[
                    const Text(
                      'سبب الرفض',
                      style: TextStyle(
                        color: AppColors.foreground,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'سيظهر هذا السبب لمسؤول الفريق / مدير الحساب وسيتم إرسال إشعار لهم.',
                      style: TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _reasonCtrl,
                      maxLength: AppConstants.maxScheduleRejectionReasonLength,
                      maxLines: 3,
                      style: const TextStyle(color: AppColors.foreground),
                      decoration: InputDecoration(
                        hintText: 'اكتب سبب الرفض هنا...',
                        hintStyle:
                            const TextStyle(color: AppColors.mutedForeground),
                        filled: true,
                        fillColor: AppColors.spaceMid,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppColors.primary),
                        ),
                        errorText: _validationError,
                      ),
                      onChanged: (_) {
                        if (_validationError != null) {
                          setState(() => _validationError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _isLoading
                                ? null
                                : () => setState(() {
                                      _showRejectField = false;
                                      _reasonCtrl.clear();
                                      _validationError = null;
                                    }),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.mutedForeground,
                              side: const BorderSide(color: AppColors.border),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('إلغاء'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _reject,
                            icon: _isLoading
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.send_rounded, size: 16),
                            label: const Text('إرسال الرفض'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.error,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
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

  Widget _chip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }
}
