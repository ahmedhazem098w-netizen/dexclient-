/// نموذج رسالة في المحادثة
class ChatMessage {
  final String id;
  final String conversationId;
  final String senderId;
  final String? content;
  final String messageType; // text | image | file
  final String? fileUrl;
  final String? fileName;
  final bool isRead;
  final DateTime createdAt;
  final String? senderName;
  final String? senderAvatar;

  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    this.content,
    this.messageType = 'text',
    this.fileUrl,
    this.fileName,
    this.isRead = false,
    required this.createdAt,
    this.senderName,
    this.senderAvatar,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final sender = json['sender'] as Map<String, dynamic>?;
    return ChatMessage(
      id: json['id'] as String,
      conversationId: json['conversation_id'] as String,
      senderId: json['sender_id'] as String,
      content: json['content'] as String?,
      messageType: json['message_type'] as String? ?? 'text',
      fileUrl: json['file_url'] as String?,
      fileName: json['file_name'] as String?,
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      senderName: sender?['name'] as String?,
      senderAvatar: sender?['avatar_url'] as String?,
    );
  }

  bool get isImage =>
      messageType == 'image' ||
      (fileUrl != null &&
          (fileUrl!.endsWith('.jpg') ||
              fileUrl!.endsWith('.jpeg') ||
              fileUrl!.endsWith('.png') ||
              fileUrl!.endsWith('.webp')));
}

/// نموذج مشارك في المحادثة
class ChatParticipant {
  final String userId;
  final String? name;
  final String? avatarUrl;
  final String? role;
  final String? lastReadAt;

  const ChatParticipant({
    required this.userId,
    this.name,
    this.avatarUrl,
    this.role,
    this.lastReadAt,
  });

  factory ChatParticipant.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>?;
    return ChatParticipant(
      userId: json['user_id'] as String,
      name: user?['name'] as String?,
      avatarUrl: user?['avatar_url'] as String?,
      role: user?['role'] as String?,
      lastReadAt: json['last_read_at'] as String?,
    );
  }
}

/// نموذج المحادثة مع آخر رسالة وعدد غير المقروءة
class ChatConversation {
  final String id;
  final String? projectId;
  final String? department;
  final DateTime createdAt;
  final DateTime lastMessageAt;
  final List<ChatParticipant> participants;
  final ChatMessage? lastMessage;
  final int unreadCount;

  const ChatConversation({
    required this.id,
    this.projectId,
    this.department,
    required this.createdAt,
    required this.lastMessageAt,
    this.participants = const [],
    this.lastMessage,
    this.unreadCount = 0,
  });

  factory ChatConversation.fromJson(
    Map<String, dynamic> json,
    String currentUserId,
  ) {
    final rawParticipants =
        (json['conversation_participants'] as List<dynamic>?) ?? [];
    final participants = rawParticipants
        .map((p) => ChatParticipant.fromJson(p as Map<String, dynamic>))
        .toList();

    ChatMessage? lastMessage;
    final lastMsgRaw = json['last_message'] as Map<String, dynamic>?;
    if (lastMsgRaw != null) {
      lastMessage = ChatMessage.fromJson(lastMsgRaw);
    }

    // حساب عدد غير المقروءة من last_read_at للمشارك الحالي
    final myParticipant =
        participants.where((p) => p.userId == currentUserId).firstOrNull;
    int unreadCount = json['unread_count'] as int? ?? 0;
    if (myParticipant?.lastReadAt != null && lastMessage != null) {
      final lastRead = DateTime.parse(myParticipant!.lastReadAt!);
      if (lastMessage.createdAt.isAfter(lastRead) &&
          lastMessage.senderId != currentUserId) {
        unreadCount = unreadCount > 0 ? unreadCount : 1;
      } else {
        unreadCount = 0;
      }
    }

    return ChatConversation(
      id: json['id'] as String,
      projectId: json['project_id'] as String?,
      department: json['department'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      lastMessageAt: json['last_message_at'] != null
          ? DateTime.parse(json['last_message_at'] as String)
          : DateTime.parse(json['created_at'] as String),
      participants: participants,
      lastMessage: lastMessage,
      unreadCount: unreadCount,
    );
  }

  /// اسم المحادثة (المشارك الآخر)
  String getDisplayName(String currentUserId) {
    final other =
        participants.where((p) => p.userId != currentUserId).firstOrNull;
    return other?.name ?? 'محادثة';
  }

  /// صورة المشارك الآخر
  String? getOtherAvatar(String currentUserId) {
    final other =
        participants.where((p) => p.userId != currentUserId).firstOrNull;
    return other?.avatarUrl;
  }

  /// بناء من نتيجة RPC get_my_conversations()
  factory ChatConversation.fromRpc(
    Map<String, dynamic> r,
    String currentUserId,
  ) {
    // بناء آخر رسالة من حقول الـ RPC المسطّحة
    ChatMessage? lastMessage;
    final lastContent = r['last_message_content'];
    final lastSenderId = r['last_message_sender_id'];
    final lastCreatedAt = r['last_message_created_at'];
    if (lastContent != null && lastSenderId != null && lastCreatedAt != null) {
      lastMessage = ChatMessage(
        id: '',
        conversationId: r['id'] as String,
        senderId: lastSenderId as String,
        content: lastContent as String?,
        messageType: r['last_message_type'] as String? ?? 'text',
        createdAt: DateTime.parse(lastCreatedAt as String),
        senderName: r['last_message_sender_name'] as String?,
      );
    }

    // بناء المشارك الآخر من حقول الـ RPC
    final List<ChatParticipant> participants = [];
    final otherUserId = r['other_user_id'];
    if (otherUserId != null) {
      participants.add(ChatParticipant(
        userId: otherUserId as String,
        name: r['other_user_name'] as String?,
        avatarUrl: r['other_user_avatar'] as String?,
      ));
    }

    return ChatConversation(
      id: r['id'] as String,
      projectId: r['project_id'] as String?,
      department: r['department'] as String?,
      createdAt: DateTime.parse(r['created_at'] as String),
      lastMessageAt: r['last_message_at'] != null
          ? DateTime.parse(r['last_message_at'] as String)
          : DateTime.parse(r['created_at'] as String),
      participants: participants,
      lastMessage: lastMessage,
      unreadCount: (r['unread_count'] as num?)?.toInt() ?? 0,
    );
  }
}
