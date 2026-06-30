class TransactionModel {
  final String id;
  final String? clientId;
  final String? accountId;
  final String type; // income | expense
  final double amount;
  final String? category;
  final String? description;
  final String transactionDate;
  final bool visibleToClient;
  final bool isApproved;
  final String? paymentMethod;
  final DateTime createdAt;

  const TransactionModel({
    required this.id,
    this.clientId,
    this.accountId,
    required this.type,
    required this.amount,
    this.category,
    this.description,
    required this.transactionDate,
    this.visibleToClient = false,
    this.isApproved = false,
    this.paymentMethod,
    required this.createdAt,
  });

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      TransactionModel(
        id: json['id'] as String? ??
            (throw FormatException('Missing transaction id')),
        clientId: json['client_id'] as String?,
        accountId: json['account_id'] as String?,
        type: json['type'] as String? ?? 'expense',
        amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
        category: json['category'] as String?,
        description: json['description'] as String?,
        transactionDate: json['transaction_date'] as String? ??
            json['created_at'] as String? ??
            '',
        visibleToClient: json['visible_to_client'] as bool? ?? false,
        isApproved: json['is_approved'] as bool? ?? false,
        paymentMethod: json['payment_method'] as String?,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now(),
      );
}
