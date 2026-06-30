import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_constants.dart';
import '../models/schedule_model.dart';

class ScheduleService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Fetch schedules for a client within a specific month
  Future<List<ScheduleModel>> getClientSchedules(
    String clientId,
    DateTime month,
  ) async {
    final startOfMonth =
        DateTime(month.year, month.month, 1).toIso8601String().split('T')[0];
    final startOfNext = month.month == 12
        ? DateTime(month.year + 1, 1, 1).toIso8601String().split('T')[0]
        : DateTime(month.year, month.month + 1, 1)
            .toIso8601String()
            .split('T')[0];

    final data = await (_supabase
            .from(AppConstants.tableSchedules)
            .select(
              '*, '
              'client:clients!schedules_client_id_fkey(id, name), '
              'project:projects!schedules_project_id_fkey(id, name), '
              'task:tasks!schedules_task_id_fkey(id, title)',
            )
            .eq('client_id', clientId)
            .gte('scheduled_date', startOfMonth)
            .lt('scheduled_date', startOfNext)
            .order('scheduled_date', ascending: true) as dynamic)
        .order('start_time', ascending: true);

    return (data as List)
        .map((e) => ScheduleModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Fetch schedules pending client approval
  Future<List<ScheduleModel>> getPendingApprovalSchedules(
    String clientId,
  ) async {
    final data = await _supabase
        .from(AppConstants.tableSchedules)
        .select(
          '*, '
          'client:clients!schedules_client_id_fkey(id, name), '
          'project:projects!schedules_project_id_fkey(id, name), '
          'task:tasks!schedules_task_id_fkey(id, title)',
        )
        .eq('client_id', clientId)
        .eq('client_approval_status', ClientApprovalStatus.pending.value)
        .order('scheduled_date', ascending: true);

    return (data as List)
        .map((e) => ScheduleModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Client approves a schedule
  Future<void> approveSchedule(String scheduleId) async {
    await _supabase.rpc(
      AppConstants.rpcApproveScheduleByClient,
      params: {'p_schedule_id': scheduleId},
    );
  }

  /// Client rejects a schedule with a mandatory reason
  Future<void> rejectSchedule(String scheduleId, String reason) async {
    final trimmedReason = reason.trim();
    if (trimmedReason.length < AppConstants.minScheduleRejectionReasonLength) {
      throw Exception(
        'سبب الرفض يجب أن يكون ${AppConstants.minScheduleRejectionReasonLength} أحرف على الأقل',
      );
    }

    if (trimmedReason.length > AppConstants.maxScheduleRejectionReasonLength) {
      throw Exception(
        'سبب الرفض يجب ألا يتجاوز ${AppConstants.maxScheduleRejectionReasonLength} حرف',
      );
    }

    await _supabase.rpc(
      AppConstants.rpcRejectScheduleByClient,
      params: {
        'p_schedule_id': scheduleId,
        'p_reason': trimmedReason,
      },
    );
  }

  /// Fetch schedules for a single day
  Future<List<ScheduleModel>> getSchedulesForDay(
    String clientId,
    DateTime day,
  ) async {
    final dateStr = day.toIso8601String().split('T')[0];

    final data = await _supabase
        .from(AppConstants.tableSchedules)
        .select(
          '*, '
          'client:clients!schedules_client_id_fkey(id, name), '
          'project:projects!schedules_project_id_fkey(id, name), '
          'task:tasks!schedules_task_id_fkey(id, title)',
        )
        .eq('client_id', clientId)
        .eq('scheduled_date', dateStr)
        .order('start_time', ascending: true);

    return (data as List)
        .map((e) => ScheduleModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
