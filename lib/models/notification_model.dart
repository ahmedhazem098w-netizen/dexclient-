class NotificationModel {
  final String id;
  final String? userId;
  final String title;
  final String? message;
  final String? link;
  final bool isRead;
  final String notificationType;
  final String? entityId;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    this.userId,
    required this.title,
    this.message,
    this.link,
    this.isRead = false,
    required this.notificationType,
    this.entityId,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        id: json['id'] as String? ??
            (throw FormatException('Missing notification id')),
        userId: json['user_id'] as String?,
        title: json['title'] as String? ?? '',
        message: json['message'] as String?,
        link: json['link'] as String?,
        isRead: json['is_read'] as bool? ?? false,
        notificationType: json['notification_type'] as String? ?? 'general',
        entityId: json['entity_id'] as String?,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now(),
      );
}
