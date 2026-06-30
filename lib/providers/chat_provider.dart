import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/chat_model.dart';
import '../services/chat_service.dart';
import 'auth_provider.dart';

// ── Service ───────────────────────────────────────────────
final chatServiceProvider = Provider<ChatService>((ref) => ChatService());

// ── قائمة المحادثات ───────────────────────────────────────
final conversationsProvider =
    FutureProvider.autoDispose<List<ChatConversation>>((ref) async {
  final session = ref.watch(currentSessionProvider);
  if (session == null) return [];
  final userId = session.user.id;
  return ref.read(chatServiceProvider).getConversations(userId);
});

// ── عدد المحادثات غير المقروءة (للشارة) ──────────────────
final chatUnreadCountProvider = StateProvider<int>((ref) => 0);

// ── Notifier للرسائل مع Realtime ─────────────────────────
class MessagesNotifier extends StateNotifier<AsyncValue<List<ChatMessage>>> {
  MessagesNotifier(this._service, this._conversationId, this._userId)
      : super(const AsyncValue.loading()) {
    _loadMessages();
    _subscribeRealtime();
  }

  final ChatService _service;
  final String _conversationId;
  final String _userId;
  RealtimeChannel? _channel;
  bool _hasMore = true;
  int _page = 0;
  static const int _pageSize = 50;

  Future<void> _loadMessages() async {
    try {
      final msgs = await _service.getMessages(
        _conversationId,
        page: _page,
        pageSize: _pageSize,
      );
      if (_page == 0) {
        state = AsyncValue.data(msgs);
      } else {
        state = state.whenData((old) => [...msgs, ...old]);
      }
      _hasMore = msgs.length >= _pageSize;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> loadMore() async {
    if (!_hasMore || state is AsyncLoading) return;
    _page++;
    await _loadMessages();
  }

  void _subscribeRealtime() {
    _channel = _service.subscribeToMessages(_conversationId, (msg) {
      state = state.whenData((msgs) {
        // تجنب التكرار
        if (msgs.any((m) => m.id == msg.id)) return msgs;
        return [...msgs, msg];
      });
      // تحديد كمقروء إذا كان من شخص آخر
      if (msg.senderId != _userId) {
        _service.markAsRead(_conversationId, _userId);
      }
    });
  }

  Future<void> sendMessage(String content) async {
    if (content.trim().isEmpty) return;
    try {
      final msg = await _service.sendMessage(
        conversationId: _conversationId,
        senderId: _userId,
        content: content.trim(),
      );
      state = state.whenData((msgs) {
        if (msgs.any((m) => m.id == msg.id)) return msgs;
        return [...msgs, msg];
      });
      // تحديد المحادثة كمقروءة بعد الإرسال
      await _service.markAsRead(_conversationId, _userId);
    } catch (_) {}
  }

  Future<void> refresh() async {
    _page = 0;
    state = const AsyncValue.loading();
    await _loadMessages();
    await _service.markAsRead(_conversationId, _userId);
  }

  @override
  void dispose() {
    _channel?.unsubscribe();
    super.dispose();
  }
}

// Provider لبناء MessagesNotifier بـ conversationId
final messagesProvider = StateNotifierProvider.autoDispose
    .family<MessagesNotifier, AsyncValue<List<ChatMessage>>, String>(
  (ref, conversationId) {
    final session = ref.watch(currentSessionProvider);
    final userId = session?.user.id ?? '';
    return MessagesNotifier(
      ref.read(chatServiceProvider),
      conversationId,
      userId,
    );
  },
);
