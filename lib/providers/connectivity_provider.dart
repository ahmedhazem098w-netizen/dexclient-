import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/connectivity_service.dart';

// ── Connectivity stream: true = online, false = offline ───
final connectivityProvider = StreamProvider<bool>((ref) {
  return ConnectivityService.instance.connectivityStream;
});

// ── Synchronous online flag (defaults to true until first event) ─
final isOnlineProvider = Provider<bool>((ref) {
  return ref.watch(connectivityProvider).valueOrNull ?? true;
});
