import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../models/transaction_model.dart';
import '../../utils/app_date_formatter.dart';
import '../../utils/number_utils.dart';

class TransactionDetailsBottomSheet extends StatelessWidget {
  final TransactionModel transaction;

  const TransactionDetailsBottomSheet({super.key, required this.transaction});

  static Future<void> show(
    BuildContext context,
    TransactionModel transaction,
  ) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TransactionDetailsBottomSheet(transaction: transaction),
    );
  }

  bool _hasText(String? value) => value != null && value.trim().isNotEmpty;

  String _title() {
    if (_hasText(transaction.description)) return transaction.description!;
    if (_hasText(transaction.category)) return transaction.category!;
    return transaction.isIncome ? 'دفعة واردة' : 'دفعة صادرة';
  }

  String _formattedTransactionDate() {
    final formatted = AppDateFormatter.formatIso(transaction.transactionDate);
    if (formatted.isNotEmpty) return formatted;
    return _hasText(transaction.transactionDate)
        ? transaction.transactionDate
        : '—';
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.isIncome;
    final color = isIncome ? AppColors.success : AppColors.error;
    final signedAmount =
        '${isIncome ? '+' : '-'}${NumberUtils.formatCurrency(transaction.amount)}';

    return DraggableScrollableSheet(
      initialChildSize: 0.58,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.spaceDeep,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 4),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isIncome
                            ? Icons.arrow_downward_rounded
                            : Icons.arrow_upward_rounded,
                        color: color,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'تفاصيل المعاملة',
                        style: TextStyle(
                          color: AppColors.foreground,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      color: AppColors.mutedForeground,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(color: AppColors.border, height: 1),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: color.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _title(),
                            style: const TextStyle(
                              color: AppColors.foreground,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            signedAmount,
                            style: TextStyle(
                              color: color,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _Badge(
                            label: isIncome ? 'وارد' : 'صادر',
                            color: color,
                            icon: isIncome
                                ? Icons.add_circle_outline_rounded
                                : Icons.remove_circle_outline_rounded,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _DetailRow(
                      icon: Icons.calendar_today_rounded,
                      label: 'تاريخ المعاملة',
                      value: _formattedTransactionDate(),
                    ),
                    if (_hasText(transaction.category))
                      _DetailRow(
                        icon: Icons.category_rounded,
                        label: 'التصنيف',
                        value: transaction.category!,
                      ),
                    if (_hasText(transaction.paymentMethod))
                      _DetailRow(
                        icon: Icons.payments_rounded,
                        label: 'طريقة الدفع',
                        value: transaction.paymentMethod!,
                      ),
                    _DetailRow(
                      icon: transaction.isApproved
                          ? Icons.verified_rounded
                          : Icons.hourglass_top_rounded,
                      label: 'حالة الاعتماد',
                      value: transaction.isApproved ? 'معتمدة' : 'قيد المراجعة',
                      valueColor: transaction.isApproved
                          ? AppColors.success
                          : AppColors.warning,
                    ),
                    _DetailRow(
                      icon: Icons.schedule_rounded,
                      label: 'تاريخ التسجيل',
                      value: AppDateFormatter.formatDateTime(
                          transaction.createdAt),
                    ),
                    if (_hasText(transaction.description)) ...[
                      const SizedBox(height: 8),
                      const _SectionTitle(title: 'الوصف'),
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
                          transaction.description!,
                          style: const TextStyle(
                            color: AppColors.foreground,
                            fontSize: 13,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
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

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: valueColor ?? AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: TextStyle(
                    color: valueColor ?? AppColors.foreground,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.foreground,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _Badge({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
