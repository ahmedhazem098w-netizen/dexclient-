class CommentModel {
  final String id;
  final String? taskId;
  final String? userId;
  final String content;
  final String? userName;
  final String? userAvatarUrl;
  final DateTime createdAt;

  const CommentModel({
    required this.id,
    this.taskId,
    this.userId,
    required this.content,
    this.userName,
    this.userAvatarUrl,
    required this.createdAt,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    // يمكن أن يكون الـ user nested object
    final user = json['user'] as Map<String, dynamic>?;
    return CommentModel(
      id: json['id'] as String? ??
          (throw FormatException('Missing comment id')),
      taskId: json['task_id'] as String?,
      userId: json['user_id'] as String?,
      content: json['content'] as String? ?? '',
      userName: user?['name'] as String?,
      userAvatarUrl: user?['avatar_url'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }
}
