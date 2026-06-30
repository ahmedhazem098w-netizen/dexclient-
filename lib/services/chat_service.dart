import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/chat_model.dart';

class ChatService {
  final _db = Supabase.instance.client;

  // ── جلب كل المحادثات عبر RPC (SECURITY DEFINER) ──────────
  // يستخدم دالة قاعدة البيانات get_my_conversations() التي تتجاوز
  // قيود RLS وتُعيد المحادثات مع آخر رسالة وعدد غير المقروء.
  Future<List<ChatConversation>> getConversations(String userId) async {
    try {
      final data = await _db.rpc('get_my_conversations');
      final List<ChatConversation> conversations = [];
      for (final row in data as List<dynamic>) {
        final r = row as Map<String, dynamic>;
        conversations.add(ChatConversation.fromRpc(r, userId));
      }
      return conversations;
    } catch (e) {
      // ignore: avoid_print
      print('[ChatService] getConversations error: $e');
      rethrow;
    }
  }

  // ── جلب رسائل محادثة (تصاعدي — الأقدم أولاً) ────────────
  Future<List<ChatMessage>> getMessages(
    String conversationId, {
    int page = 0,
    int pageSize = 50,
  }) async {
    final from = page * pageSize;
    // استخدام sender(id,name,avatar_url) بدلاً من FK المسمى
    // للتوافق مع جميع إصدارات Supabase
    final data = await _db
        .from('messages')
        .select(
            'id, conversation_id, sender_id, content, message_type, file_url, file_name, is_read, created_at, sender:users(id, name, avatar_url)')
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: false)
        .range(from, from + pageSize - 1);

    return (data as List<dynamic>)
        .map((m) => ChatMessage.fromJson(m as Map<String, dynamic>))
        .toList()
        .reversed
        .toList();
  }

  // ── إرسال رسالة ──────────────────────────────────────────
  Future<ChatMessage> sendMessage({
    required String conversationId,
    required String senderId,
    required String content,
    String messageType = 'text',
    String? fileUrl,
    String? fileName,
  }) async {
    final currentUserId = _db.auth.currentUser?.id;
    if (currentUserId == null || currentUserId != senderId) {
      throw StateError('Cannot send chat messages for another user.');
    }

    final data = await _db
        .from('messages')
        .insert({
          'conversation_id': conversationId,
          'sender_id': currentUserId,
          'content': content,
          'message_type': messageType,
          if (fileUrl != null) 'file_url': fileUrl,
          if (fileName != null) 'file_name': fileName,
        })
        .select(
            'id, conversation_id, sender_id, content, message_type, file_url, file_name, is_read, created_at, sender:users(id, name, avatar_url)')
        .single();

    return ChatMessage.fromJson(data);
  }

  // ── تحديد المحادثة كمقروءة ────────────────────────────────
  Future<void> markAsRead(String conversationId, String userId) async {
    final currentUserId = _db.auth.currentUser?.id;
    if (currentUserId == null || currentUserId != userId) return;

    await _db
        .from('conversation_participants')
        .update({'last_read_at': DateTime.now().toIso8601String()})
        .eq('conversation_id', conversationId)
        .eq('user_id', currentUserId);
  }

  // ── الاشتراك في رسائل جديدة (Realtime) ───────────────────
  RealtimeChannel subscribeToMessages(
    String conversationId,
    void Function(ChatMessage) onMessage,
  ) {
    return Supabase.instance.client
        .channel('messages:$conversationId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'conversation_id',
            value: conversationId,
          ),
          callback: (payload) async {
            // جلب الرسالة مع بيانات المرسل
            try {
              final data = await Supabase.instance.client
                  .from('messages')
                  .select(
                      'id, conversation_id, sender_id, content, message_type, file_url, file_name, is_read, created_at, sender:users(id, name, avatar_url)')
                  .eq('id', payload.newRecord['id'] as String)
                  .single();
              onMessage(ChatMessage.fromJson(data));
            } catch (_) {}
          },
        )
        .subscribe();
  }

  // ── عدد المحادثات غير المقروءة للشارة ────────────────────
  // يستخدم get_my_conversations() التي تُعيد unread_count لكل محادثة
  Future<int> getTotalUnreadCount(String userId) async {
    try {
      final data = await _db.rpc('get_my_conversations');
      int total = 0;
      for (final row in data as List<dynamic>) {
        total += (row as Map<String, dynamic>)['unread_count'] as int? ?? 0;
      }
      return total;
    } catch (_) {
      return 0;
    }
  }
}
