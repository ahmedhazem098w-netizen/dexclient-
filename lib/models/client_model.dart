class ClientModel {
  final String id;
  final String? userId;
  final String name;
  final String? email;
  final String? phone;
  final String? notes;
  final String? avatarUrl;
  final DateTime createdAt;

  const ClientModel({
    required this.id,
    this.userId,
    required this.name,
    this.email,
    this.phone,
    this.notes,
    this.avatarUrl,
    required this.createdAt,
  });

  factory ClientModel.fromJson(Map<String, dynamic> json) => ClientModel(
        id: json['id'] as String? ??
            (throw FormatException('Missing client id')),
        userId: json['user_id'] as String?,
        name: json['name'] as String? ?? 'عميل',
        email: json['email'] as String?,
        phone: json['phone'] as String?,
        notes: json['notes'] as String?,
        avatarUrl: json['avatar_url'] as String?,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now(),
      );
}
