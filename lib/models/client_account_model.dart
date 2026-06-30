import 'package_model.dart';

class ClientAccountModel {
  final String id;
  final String clientId;
  final String? packageId;
  final String? packageName;
  final String? packageNameAr;
  final double? packagePrice;
  final String? packageDescription;
  final String? packageDescriptionAr;
  final int? packageDurationDays;
  final double remainingBalance;
  final String startDate;
  final String? endDate;
  final bool isActive;
  final String? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ClientAccountModel({
    required this.id,
    required this.clientId,
    this.packageId,
    this.packageName,
    this.packageNameAr,
    this.packagePrice,
    this.packageDescription,
    this.packageDescriptionAr,
    this.packageDurationDays,
    required this.remainingBalance,
    required this.startDate,
    this.endDate,
    this.isActive = true,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  double get usedAmount => (packagePrice ?? 0) - remainingBalance;
  bool get isExpired =>
      endDate != null &&
      DateTime.tryParse(endDate!)?.isBefore(DateTime.now()) == true;
  bool get isInDebt => remainingBalance < 0;

  PackageModel? get package => packageId != null && packageName != null
      ? PackageModel(
          id: packageId!,
          name: packageName!,
          nameAr: packageNameAr,
          price: packagePrice ?? 0,
          description: packageDescription,
          descriptionAr: packageDescriptionAr,
          durationDays: packageDurationDays ?? 0,
        )
      : null;

  factory ClientAccountModel.fromJson(Map<String, dynamic> json) =>
      ClientAccountModel(
        id: json['id'] as String? ??
            (throw FormatException('Missing account id')),
        clientId: json['client_id'] as String? ??
            (throw FormatException('Missing client_id')),
        packageId: json['package_id'] as String?,
        packageName: json['package_name'] as String?,
        packageNameAr: json['package_name_ar'] as String?,
        packagePrice: (json['package_price'] as num?)?.toDouble(),
        packageDescription: json['package_description'] as String?,
        packageDescriptionAr: json['package_description_ar'] as String?,
        packageDurationDays: (json['package_duration_days'] as num?)?.toInt(),
        remainingBalance:
            (json['remaining_balance'] as num?)?.toDouble() ?? 0.0,
        startDate: json['start_date'] as String? ?? '',
        endDate: json['end_date'] as String?,
        isActive: json['is_active'] as bool? ?? true,
        createdBy: json['created_by'] as String?,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now(),
        updatedAt: json['updated_at'] != null
            ? DateTime.parse(json['updated_at'] as String)
            : DateTime.now(),
      );
}
