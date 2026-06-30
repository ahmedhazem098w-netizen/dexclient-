import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/app_colors.dart';
import '../../models/transaction_model.dart';
import '../../providers/account_provider.dart';
import '../../utils/app_date_formatter.dart';
import '../../utils/number_utils.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/loading_widget.dart';
import 'transaction_details_bottom_sheet.dart';

class TransactionHistoryScreen extends ConsumerWidget {
  const TransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(clientTransactionsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('سجل المعاملات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(clientTransactionsProvider),
          ),
        ],
      ),
      body: transactionsAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, _) => AppErrorWidget(
          message: 'تعذر تحميل المعاملات',
          onRetry: () => ref.invalidate(clientTransactionsProvider),
        ),
        data: (transactions) {
          if (transactions.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.receipt_long_outlined,
              title: 'لا توجد معاملات',
              subtitle: 'لم يتم تسجيل أي معاملات بعد',
            );
          }

          // Group by month
          final grouped = <String, List<TransactionModel>>{};
          for (final t in transactions) {
            final key = _monthKey(t.transactionDate);
            grouped.putIfAbsent(key, () => []).add(t);
          }

          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.card,
            onRefresh: () async => ref.invalidate(clientTransactionsProvider),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: grouped.entries.map((entry) {
                final monthTotal = entry.value.fold<double>(
                  0,
                  (sum, t) => sum + (t.isIncome ? t.amount : -t.amount),
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _MonthHeader(month: entry.key, total: monthTotal),
                    ...entry.value.map(
                      (t) => _TransactionItem(transaction: t),
                    ),
                    const SizedBox(height: 8),
                  ],
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }

  String _monthKey(String dateStr) {
    final d = DateTime.tryParse(dateStr);
    if (d == null) return dateStr;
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
      'ديسمبر'
    ];
    return '${months[d.month]} ${d.year}';
  }
}

class _MonthHeader extends StatelessWidget {
  final String month;
  final double total;

  const _MonthHeader({required this.month, required this.total});

  @override
  Widget build(BuildContext context) {
    final positive = total >= 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Text(
            month,
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          Text(
            '${positive ? '+' : ''}${NumberUtils.formatCurrency(total)}',
            style: TextStyle(
              color: positive ? AppColors.success : AppColors.error,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionItem extends StatelessWidget {
  final TransactionModel transaction;

  const _TransactionItem({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.isIncome;
    final color = isIncome ? AppColors.success : AppColors.error;

    return InkWell(
      onTap: () => TransactionDetailsBottomSheet.show(context, transaction),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isIncome
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                color: color,
                size: 14,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.description ??
                        transaction.category ??
                        (isIncome ? 'دفعة واردة' : 'دفعة صادرة'),
                    style: const TextStyle(
                        color: AppColors.foreground, fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        AppDateFormatter.formatIso(transaction.transactionDate),
                        style: const TextStyle(
                            color: AppColors.mutedForeground, fontSize: 11),
                      ),
                      if (transaction.paymentMethod != null) ...[
                        const Text(' · ',
                            style: TextStyle(
                                color: AppColors.mutedForeground,
                                fontSize: 11)),
                        Text(
                          transaction.paymentMethod!,
                          style: const TextStyle(
                              color: AppColors.mutedForeground, fontSize: 11),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${isIncome ? '+' : '-'}${NumberUtils.formatCurrency(transaction.amount)}',
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
