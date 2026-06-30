import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/auth_service.dart';

/// Provider للـ AuthService
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

/// Stream provider لحالة الـ Auth
final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

/// الجلسة الحالية (nullable)
final currentSessionProvider = Provider<Session?>((ref) {
  return ref.watch(authStateProvider).valueOrNull?.session;
});

/// هل المستخدم مسجل دخول
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(currentSessionProvider) != null;
});

/// StateNotifier لإدارة عملية Login
class LoginNotifier extends StateNotifier<AsyncValue<void>> {
  LoginNotifier(this._authService) : super(const AsyncValue.data(null));

  final AuthService _authService;

  Future<bool> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      await _authService.signIn(email, password);
      state = const AsyncValue.data(null);
      return true;
    } on AuthException catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  void reset() => state = const AsyncValue.data(null);
}

final loginProvider =
    StateNotifierProvider.autoDispose<LoginNotifier, AsyncValue<void>>((ref) {
  return LoginNotifier(ref.watch(authServiceProvider));
});

/// Provider لتسجيل الخروج
final signOutProvider = Provider<Future<void> Function()>((ref) {
  return () => ref.read(authServiceProvider).signOut();
});
