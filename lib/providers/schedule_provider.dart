import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/schedule_model.dart';
import '../services/schedule_service.dart';
import 'client_provider.dart';

// ── Service provider ──────────────────────────────────────
final scheduleServiceProvider =
    Provider<ScheduleService>((ref) => ScheduleService());

// ── Selected month (for calendar navigation) ──────────────
final selectedMonthProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month);
});

// ── Schedules for selected month ──────────────────────────
final clientSchedulesProvider =
    FutureProvider.autoDispose<List<ScheduleModel>>((ref) async {
  final clientId = await ref.watch(clientIdProvider.future);
  if (clientId == null) return [];
  final month = ref.watch(selectedMonthProvider);
  return ref.read(scheduleServiceProvider).getClientSchedules(clientId, month);
});

// ── Schedules for a specific day ──────────────────────────
final schedulesForDayProvider = FutureProvider.autoDispose
    .family<List<ScheduleModel>, DateTime>((ref, day) async {
  final clientId = await ref.watch(clientIdProvider.future);
  if (clientId == null) return [];
  return ref.read(scheduleServiceProvider).getSchedulesForDay(clientId, day);
});

// ── Schedules pending client approval ─────────────────────
final pendingScheduleApprovalProvider =
    FutureProvider.autoDispose<List<ScheduleModel>>((ref) async {
  final clientId = await ref.watch(clientIdProvider.future);
  if (clientId == null) return [];
  return ref
      .read(scheduleServiceProvider)
      .getPendingApprovalSchedules(clientId);
});
