import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../providers/task_provider.dart';

class CreateRequestScreen extends ConsumerStatefulWidget {
  const CreateRequestScreen({super.key});

  @override
  ConsumerState<CreateRequestScreen> createState() =>
      _CreateRequestScreenState();
}

class _CreateRequestScreenState extends ConsumerState<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String _department = 'photography';
  DateTime? _deadline;
  TimeOfDay? _preferredTime;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  DateTime? get _combinedDeadline {
    if (_deadline == null) return null;
    if (_preferredTime == null) return _deadline;
    return DateTime(
      _deadline!.year,
      _deadline!.month,
      _deadline!.day,
      _preferredTime!.hour,
      _preferredTime!.minute,
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    await ref.read(createRequestProvider.notifier).create(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          department: _department,
          deadline: _combinedDeadline,
        );

    final state = ref.read(createRequestProvider);
    if (!mounted) return;

    if (state.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فشل الإرسال: ${state.error}'),
          backgroundColor: AppColors.error,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إرسال طلبك بنجاح ✓'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(createRequestProvider);
    final isLoading = state.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('طلب جديد')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            // ── Title ─────────────────────────────────
            const _FieldLabel(label: 'عنوان الطلب *'),
            const SizedBox(height: 6),
            _TextField(
              controller: _titleCtrl,
              hint: 'اكتب عنواناً واضحاً للطلب',
              validator: (v) => v == null || v.trim().length < 5
                  ? 'العنوان يجب أن يكون 5 أحرف على الأقل'
                  : null,
            ),
            const SizedBox(height: 16),

            // ── Description ───────────────────────────
            const _FieldLabel(label: 'وصف الطلب *'),
            const SizedBox(height: 6),
            _TextField(
              controller: _descCtrl,
              hint: 'اشرح تفاصيل طلبك بوضوح...',
              maxLines: 4,
              validator: (v) => v == null || v.trim().length < 10
                  ? 'الوصف يجب أن يكون 10 أحرف على الأقل'
                  : null,
            ),
            const SizedBox(height: 16),

            // ── Department ────────────────────────────
            const _FieldLabel(label: 'القسم المطلوب'),
            const SizedBox(height: 8),
            Row(
              children: [
                _DeptCard(
                  label: 'تصوير',
                  icon: Icons.camera_alt_rounded,
                  selected: _department == 'photography',
                  onTap: () => setState(() => _department = 'photography'),
                ),
                const SizedBox(width: 10),
                _DeptCard(
                  label: 'محتوى',
                  icon: Icons.edit_note_rounded,
                  selected: _department == 'content',
                  onTap: () => setState(() => _department = 'content'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Deadline ──────────────────────────────
            const _FieldLabel(label: 'الموعد المطلوب (اختياري)'),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(const Duration(days: 7)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                  builder: (ctx, child) => Theme(
                    data: Theme.of(ctx).copyWith(
                      colorScheme: const ColorScheme.dark(
                        primary: AppColors.primary,
                        surface: AppColors.spaceDeep,
                      ),
                    ),
                    child: child!,
                  ),
                );
                if (picked != null) {
                  setState(() => _deadline = picked);
                }
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.spaceMid,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        size: 16, color: AppColors.mutedForeground),
                    const SizedBox(width: 10),
                    Text(
                      _deadline == null
                          ? 'اختر تاريخاً (اختياري)'
                          : '${_deadline!.year}-${_deadline!.month.toString().padLeft(2, '0')}-${_deadline!.day.toString().padLeft(2, '0')}',
                      style: TextStyle(
                        color: _deadline == null
                            ? AppColors.mutedForeground
                            : AppColors.foreground,
                        fontSize: 14,
                      ),
                    ),
                    const Spacer(),
                    if (_deadline != null)
                      GestureDetector(
                        onTap: () => setState(() {
                          _deadline = null;
                          _preferredTime = null;
                        }),
                        child: const Icon(Icons.clear_rounded,
                            size: 16, color: AppColors.mutedForeground),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Preferred time (only when date is set) ───
            const _FieldLabel(label: 'الوقت المفضل (اختياري)'),
            const SizedBox(height: 6),
            Opacity(
              opacity: _deadline == null ? 0.4 : 1.0,
              child: AbsorbPointer(
                absorbing: _deadline == null,
                child: GestureDetector(
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: _preferredTime ?? TimeOfDay.now(),
                      builder: (ctx, child) => Theme(
                        data: Theme.of(ctx).copyWith(
                          colorScheme: const ColorScheme.dark(
                            primary: AppColors.primary,
                            surface: AppColors.spaceDeep,
                          ),
                        ),
                        child: child!,
                      ),
                    );
                    if (picked != null) setState(() => _preferredTime = picked);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.spaceMid,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.access_time_rounded,
                            size: 16, color: AppColors.mutedForeground),
                        const SizedBox(width: 10),
                        Text(
                          _deadline == null
                              ? 'اختر تاريخاً أولاً'
                              : _preferredTime == null
                                  ? 'اختر وقتاً (اختياري)'
                                  : _preferredTime!.format(context),
                          style: TextStyle(
                            color: _preferredTime == null
                                ? AppColors.mutedForeground
                                : AppColors.foreground,
                            fontSize: 14,
                          ),
                        ),
                        const Spacer(),
                        if (_preferredTime != null)
                          GestureDetector(
                            onTap: () => setState(() => _preferredTime = null),
                            child: const Icon(Icons.clear_rounded,
                                size: 16, color: AppColors.mutedForeground),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        decoration: const BoxDecoration(
          color: AppColors.spaceDeep,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: ElevatedButton(
          onPressed: isLoading ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.background,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: AppColors.background),
                )
              : const Text(
                  'إرسال الطلب',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
        ),
      ),
    );
  }
}

// ── Field helpers ─────────────────────────────────────────
class _FieldLabel extends StatelessWidget {
  final String label;

  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
          color: AppColors.foreground,
          fontSize: 13,
          fontWeight: FontWeight.w600),
    );
  }
}

class _TextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final FormFieldValidator<String>? validator;

  const _TextField({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(color: AppColors.foreground, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle:
            const TextStyle(color: AppColors.mutedForeground, fontSize: 13),
        filled: true,
        fillColor: AppColors.spaceMid,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
    );
  }
}

class _DeptCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _DeptCard({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.12)
                : AppColors.spaceMid,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 22,
                color: selected ? AppColors.primary : AppColors.mutedForeground,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color:
                      selected ? AppColors.primary : AppColors.mutedForeground,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
