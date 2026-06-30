import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/client_account_model.dart';
import '../models/transaction_model.dart';
import '../services/account_service.dart';
import '../services/transaction_service.dart';
import 'client_provider.dart';

// ── Service providers ─────────────────────────────────────
final accountServiceProvider =
    Provider<AccountService>((ref) => AccountService());

final transactionServiceProvider =
    Provider<TransactionService>((ref) => TransactionService());

// ── Client accounts list ──────────────────────────────────
final clientAccountsProvider =
    FutureProvider.autoDispose<List<ClientAccountModel>>((ref) async {
  final clientId = await ref.watch(clientIdProvider.future);
  if (clientId == null) return [];
  return ref.read(accountServiceProvider).getMyAccounts(clientId);
});

// ── Currently selected account index (for multi-account Dropdown) ─
// Note: NOT autoDispose — preserves selection when navigating away and back
final selectedAccountIndexProvider = StateProvider<int>((ref) => 0);

// ── Convenience: selected account ─────────────────────────
final selectedAccountProvider = Provider<ClientAccountModel?>((ref) {
  final accounts = ref.watch(clientAccountsProvider).valueOrNull ?? [];
  final idx = ref.watch(selectedAccountIndexProvider);
  if (accounts.isEmpty) return null;
  return accounts[idx.clamp(0, accounts.length - 1)];
});

// ── Transactions for selected account ─────────────────────
final clientTransactionsProvider =
    FutureProvider.autoDispose<List<TransactionModel>>((ref) async {
  final clientId = await ref.watch(clientIdProvider.future);
  if (clientId == null) return [];
  final account = ref.watch(selectedAccountProvider);
  return ref
      .read(transactionServiceProvider)
      .getVisibleTransactions(clientId, accountId: account?.id);
});
