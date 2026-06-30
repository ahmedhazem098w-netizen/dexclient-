import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/app_colors.dart';
import '../../config/routes.dart';
import '../../models/client_account_model.dart';
import '../../models/transaction_model.dart';
import '../../providers/account_provider.dart';
import '../../utils/app_date_formatter.dart';
import '../../utils/number_utils.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/shimmer_loading.dart';
import 'transaction_details_bottom_sheet.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(clientAccountsProvider);
    final selectedIdx = ref.watch(selectedAccountIndexProvider);
    final transactionsAsync = ref.watch(clientTransactionsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('حسابي'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: 'سجل المعاملات',
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.transactions),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.invalidate(clientAccountsProvider);
              ref.invalidate(clientTransactionsProvider);
            },
          ),
        ],
      ),
      body: accountsAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(16),
          child: StatsRowShimmer(count: 2),
        ),
        error: (e, _) => AppErrorWidget(
          message: 'تعذر تحميل الحساب\n${e.toString()}',
          onRetry: () => ref.invalidate(clientAccountsProvider),
        ),
        data: (accounts) {
          if (accounts.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.account_balance_wallet_outlined,
              title: 'لا يوجد حساب',
              subtitle: 'تواصل مع مدير حسابك لإنشاء حساب',
            );
          }

          final account = accounts[selectedIdx.clamp(0, accounts.length - 1)];

          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.card,
            onRefresh: () async {
              ref.invalidate(clientAccountsProvider);
              ref.invalidate(clientTransactionsProvider);
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                // ── Account selector if multiple ──────────
                if (accounts.length > 1) ...[
                  DropdownButtonFormField<int>(
                    value: selectedIdx.clamp(0, accounts.length - 1),
                    decoration: InputDecoration(
                      labelText: 'اختر الحساب',
                      labelStyle:
                          const TextStyle(color: AppColors.mutedForeground),
                      filled: true,
                      fillColor: AppColors.spaceMid,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                    dropdownColor: AppColors.spaceDeep,
                    style: const TextStyle(color: AppColors.foreground),
                    items: accounts
                        .asMap()
                        .entries
                        .map((e) => DropdownMenuItem(
                              value: e.key,
                              child: Text(e.value.packageNameAr ??
                                  e.value.packageName ??
                                  'حساب ${e.key + 1}'),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        ref.read(selectedAccountIndexProvider.notifier).state =
                            v;
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                ],

                // ── Balance card ──────────────────────────
                _BalanceCard(account: account),
                const SizedBox(height: 16),

                // ── Recent transactions ───────────────────
                Row(
                  children: [
                    const Icon(Icons.receipt_long_outlined,
                        size: 16, color: AppColors.primary),
                    const SizedBox(width: 6),
                    const Text(
                      'آخر المعاملات',
                      style: TextStyle(
                        color: AppColors.foreground,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.transactions),
                      child: const Text('عرض الكل',
                          style: TextStyle(
                              color: AppColors.primary, fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                transactionsAsync.when(
                  loading: () => const LoadingShimmerList(),
                  error: (e, _) => AppErrorWidget(
                      message: 'تعذر تحميل المعاملات\n${e.toString()}'),
                  data: (transactions) {
                    if (transactions.isEmpty) {
                      return const EmptyStateWidget(
                        icon: Icons.receipt_outlined,
                        title: 'لا توجد معاملات',
                      );
                    }
                    final recent = transactions.take(10).toList();
                    return Column(
                      children: recent
                          .map((t) => _TransactionRow(transaction: t))
                          .toList(),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Balance card ──────────────────────────────────────────
class _BalanceCard extends StatelessWidget {
  final ClientAccountModel account;

  const _BalanceCard({required this.account});

  @override
  Widget build(BuildContext context) {
    final balance = account.remainingBalance;
    final balanceColor = account.isInDebt
        ? AppColors.error
        : balance < 500
            ? AppColors.warning
            : AppColors.success;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.spaceDeep, AppColors.spaceMid],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'الرصيد المتبقي',
            style: TextStyle(color: AppColors.mutedForeground, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Text(
            NumberUtils.formatCurrency(balance),
            style: TextStyle(
              color: balanceColor,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (account.isInDebt)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                'رصيد سالب — تواصل مع مدير حسابك',
                style: TextStyle(color: AppColors.error, fontSize: 11),
              ),
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              _StatItem(
                  label: 'تاريخ البداية',
                  value: AppDateFormatter.formatIso(account.startDate)),
              const SizedBox(width: 20),
              if (account.endDate != null)
                _StatItem(
                    label: 'تاريخ الانتهاء',
                    value: AppDateFormatter.formatIso(account.endDate),
                    valueColor: account.isExpired
                        ? AppColors.error
                        : AppColors.foreground),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: account.isActive
                      ? AppColors.success.withValues(alpha: 0.15)
                      : AppColors.error.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  account.isActive ? 'نشط' : 'غير نشط',
                  style: TextStyle(
                    color:
                        account.isActive ? AppColors.success : AppColors.error,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _StatItem({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.mutedForeground, fontSize: 10)),
        Text(
          value,
          style: TextStyle(
              color: valueColor ?? AppColors.foreground,
              fontSize: 12,
              fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

// ── Transaction row ───────────────────────────────────────
class _TransactionRow extends StatelessWidget {
  final TransactionModel transaction;

  const _TransactionRow({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.isIncome;
    final color = isIncome ? AppColors.success : AppColors.error;

    return InkWell(
      onTap: () => TransactionDetailsBottomSheet.show(context, transaction),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.spaceMid,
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
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.description ?? transaction.category ?? 'معاملة',
                    style: const TextStyle(
                        color: AppColors.foreground, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    AppDateFormatter.formatIso(transaction.transactionDate),
                    style: const TextStyle(
                        color: AppColors.mutedForeground, fontSize: 11),
                  ),
                ],
              ),
            ),
            Text(
              '${isIncome ? '+' : '-'}${NumberUtils.formatCurrency(transaction.amount)}',
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Simple shimmer placeholder list ───────────────────────
class LoadingShimmerList extends StatelessWidget {
  const LoadingShimmerList({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        5,
        (_) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.spaceMid,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}
