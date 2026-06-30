import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/client_model.dart';
import '../services/client_service.dart';

final clientServiceProvider = Provider<ClientService>((ref) => ClientService());

/// clientId للمستخدم الحالي
final clientIdProvider = FutureProvider<String?>((ref) async {
  return ref.watch(clientServiceProvider).getClientId();
});

/// بيانات العميل الكاملة
final clientProfileProvider = FutureProvider<ClientModel?>((ref) async {
  return ref.watch(clientServiceProvider).getClientProfile();
});
