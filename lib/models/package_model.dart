class PackageModel {
  final String id;
  final String name;
  final String? nameAr;
  final double price;
  final String? description;
  final String? descriptionAr;
  final int durationDays;
  final bool isActive;

  const PackageModel({
    required this.id,
    required this.name,
    this.nameAr,
    required this.price,
    this.description,
    this.descriptionAr,
    required this.durationDays,
    this.isActive = true,
  });

  factory PackageModel.fromJson(Map<String, dynamic> json) => PackageModel(
        id: json['id'] as String? ??
            (throw FormatException('Missing package id')),
        name: json['name'] as String? ?? '',
        nameAr: json['name_ar'] as String?,
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
        description: json['description'] as String?,
        descriptionAr: json['description_ar'] as String?,
        durationDays: (json['duration_days'] as num?)?.toInt() ?? 0,
        isActive: json['is_active'] as bool? ?? true,
      );
}
