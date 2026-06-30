import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_constants.dart';
import '../models/task_model.dart';
import 'cache_service.dart';

class TaskFilters {
  final String? status;
  final String? department;
  final String? taskType;
  final String? search;
  final String? dateFrom;
  final String? dateTo;

  const TaskFilters({
    this.status,
    this.department,
    this.taskType,
    this.search,
    this.dateFrom,
    this.dateTo,
  });

  @override
  bool operator ==(Object other) =>
      other is TaskFilters &&
      other.status == status &&
      other.department == department &&
      other.taskType == taskType &&
      other.search == search &&
      other.dateFrom == dateFrom &&
      other.dateTo == dateTo;

  @override
  int get hashCode =>
      Object.hash(status, department, taskType, search, dateFrom, dateTo);
}

class TaskListResult {
  final List<TaskModel> tasks;
  final int totalCount;

  const TaskListResult({required this.tasks, required this.totalCount});
}

class TaskStatsResult {
  final int total;
  final int inProgress;
  final int overdue;
  final int completedOrApproved;

  const TaskStatsResult({
    required this.total,
    required this.inProgress,
    required this.overdue,
    required this.completedOrApproved,
  });
}

class TaskService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ── Sanitize search (prevent injection via ilike) ─────────
  static String _sanitize(String s) =>
      s.replaceAll('%', '\\%').replaceAll('_', '\\_');

  // ── Paginated task list for a client ─────────────────────
  Future<TaskListResult> getClientTasks(
    String clientId, {
    TaskFilters filters = const TaskFilters(),
    int page = 1,
    int pageSize = AppConstants.defaultPageSize,
  }) async {
    // Build filter query FIRST, then apply order/range/count
    var filterQuery = _supabase
        .from(AppConstants.tableTasks)
        .select(
          'id, title, description, status, priority, department, task_type, '
          'deadline, client_feedback, revision_notes, request_type, '
          'request_status, company_name, created_at, updated_at, '
          'assigned_user:users!tasks_assigned_to_fkey(id, name, avatar_url), '
          'creator:users!tasks_created_by_fkey(id, name, avatar_url), '
          'project:projects(id, name, status), '
          'attachments(count), comments(count)',
        )
        .eq('client_id', clientId);

    if (filters.status != null && filters.status != 'all') {
      filterQuery = filterQuery.eq('status', filters.status!);
    }
    if (filters.department != null && filters.department != 'all') {
      filterQuery = filterQuery.eq('department', filters.department!);
    }
    if (filters.taskType != null && filters.taskType != 'all') {
      filterQuery = filterQuery.eq('task_type', filters.taskType!);
    }
    if (filters.search != null && filters.search!.trim().isNotEmpty) {
      final safe = _sanitize(filters.search!.trim());
      filterQuery =
          filterQuery.or('title.ilike.%$safe%,description.ilike.%$safe%');
    }
    if (filters.dateFrom != null) {
      filterQuery = filterQuery.gte('created_at', filters.dateFrom!);
    }
    if (filters.dateTo != null) {
      filterQuery = filterQuery.lte('created_at', '${filters.dateTo}T23:59:59');
    }

    final response = await filterQuery
        .order('updated_at', ascending: false)
        .range((page - 1) * pageSize, page * pageSize - 1)
        .count(CountOption.exact);

    final tasks = (response.data as List)
        .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return TaskListResult(tasks: tasks, totalCount: response.count);
  }

  // ── Stats (4 parallel COUNT queries) ─────────────────────
  Future<TaskStatsResult> getClientTaskStats(String clientId) async {
    final now = DateTime.now().toIso8601String();

    final results = await Future.wait([
      // total
      _supabase.from(AppConstants.tableTasks).count().eq('client_id', clientId),
      // in_progress
      _supabase
          .from(AppConstants.tableTasks)
          .count()
          .eq('client_id', clientId)
          .eq('status', 'in_progress'),
      // completed or approved
      _supabase
          .from(AppConstants.tableTasks)
          .count()
          .eq('client_id', clientId)
          .filter('status', 'in', '(completed,approved)'),
      // overdue
      _supabase
          .from(AppConstants.tableTasks)
          .count()
          .eq('client_id', clientId)
          .lt('deadline', now)
          .not('status', 'in', '(approved,completed)'),
    ]);

    return TaskStatsResult(
      total: results[0],
      inProgress: results[1],
      completedOrApproved: results[2],
      overdue: results[3],
    );
  }

  // ── Tasks awaiting client review ─────────────────────────
  Future<List<TaskModel>> getTasksForReview(String clientId) async {
    final data = await _supabase
        .from(AppConstants.tableTasks)
        .select(
          '*, '
          'assigned_user:users!tasks_assigned_to_fkey(id, name, avatar_url), '
          'creator:users!tasks_created_by_fkey(id, name, avatar_url), '
          'project:projects(id, name, status), '
          'attachments(id, file_url, file_name, file_type, created_at)',
        )
        .eq('client_id', clientId)
        .eq('status', 'client_review')
        .order('updated_at', ascending: false);

    return (data as List)
        .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Tasks the client sent back for revision ───────────────
  Future<List<TaskModel>> getClientRevisions(String clientId) async {
    final data = await _supabase
        .from(AppConstants.tableTasks)
        .select(
          '*, '
          'assigned_user:users!tasks_assigned_to_fkey(id, name, avatar_url), '
          'creator:users!tasks_created_by_fkey(id, name, avatar_url), '
          'project:projects(id, name, status), '
          'attachments(id, file_url, file_name, file_type, created_at)',
        )
        .eq('client_id', clientId)
        .eq('status', 'client_revision')
        .order('updated_at', ascending: false);

    return (data as List)
        .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Task details (with full attachments + comments) ───────
  Future<TaskModel?> getTaskDetails(String clientId, String taskId) async {
    final taskData = await _supabase
        .from(AppConstants.tableTasks)
        .select(
          '*, '
          'assigned_user:users!tasks_assigned_to_fkey(id, name, avatar_url), '
          'creator:users!tasks_created_by_fkey(id, name, avatar_url), '
          'project:projects(id, name, status)',
        )
        .eq('id', taskId)
        .eq('client_id', clientId)
        .maybeSingle();

    if (taskData == null) return null;

    final results = await Future.wait([
      _supabase
          .from(AppConstants.tableAttachments)
          .select(
              'id, file_url, file_name, file_type, file_size, uploaded_by, is_final, created_at, task_id')
          .eq('task_id', taskId)
          .order('created_at', ascending: false),
      _supabase
          .from(AppConstants.tableComments)
          .select('*, user:users(id, name, avatar_url)')
          .eq('task_id', taskId)
          .order('created_at', ascending: true),
    ]);

    taskData['attachments'] = results[0] as List;
    taskData['comments'] = results[1] as List;
    return TaskModel.fromJson(taskData);
  }

  // ── Approve task via RPC (race-condition safe) ────────────
  Future<void> approveTask(String taskId, {String? feedback}) async {
    await _supabase.rpc(AppConstants.rpcApproveTaskSafe, params: {
      'p_task_id': taskId,
      if (feedback != null && feedback.trim().isNotEmpty)
        'p_feedback': feedback.trim(),
    });
  }

  // ── Reject task (request revision) via RPC ────────────────
  Future<void> rejectTask(String taskId, String revisionNotes) async {
    if (revisionNotes.trim().length < AppConstants.minRevisionNotesLength) {
      throw Exception(
          'ملاحظات التعديل يجب أن تكون ${AppConstants.minRevisionNotesLength} أحرف على الأقل');
    }
    await _supabase.rpc(AppConstants.rpcRejectTaskSafe, params: {
      'p_task_id': taskId,
      'p_revision_notes': revisionNotes.trim(),
    });
  }

  // ── Create client request (new task from client) ──────────
  Future<void> createClientRequest({
    required String clientId,
    required String createdBy,
    required String title,
    required String description,
    String? department,
    String? taskType,
    String requestType = 'new_task',
    String? projectId,
    DateTime? deadline,
  }) async {
    final currentUserId = _supabase.auth.currentUser?.id;
    if (currentUserId == null || currentUserId != createdBy) {
      throw StateError('Cannot create a request for another user.');
    }

    // Assignment is handled automatically by the DB trigger (auto_assign_team_leader)
    // We deliberately do NOT set assigned_to here for security reasons.
    await _supabase.from(AppConstants.tableTasks).insert({
      'title': title.trim(),
      'description': description.trim(),
      'status': 'new',
      'priority': 'medium',
      if (department != null) 'department': department,
      if (taskType != null) 'task_type': taskType,
      'workflow_stage': 'none',
      'request_type': requestType,
      'request_status': 'pending_approval',
      'client_id': clientId,
      'created_by': createdBy,
      if (projectId != null) 'project_id': projectId,
      if (deadline != null)
        'deadline': deadline.toIso8601String().split('T')[0],
    });
  }

  // ── Client requests list ──────────────────────────────────
  Future<List<TaskModel>> getClientRequests(
    String clientId, {
    String? requestStatus,
    String? requestType,
    String? department,
  }) async {
    var filterQuery = _supabase
        .from(AppConstants.tableTasks)
        .select(
            '*, project:projects(id, name, status), assigned_user:users!tasks_assigned_to_fkey(id, name, avatar_url)')
        .eq('client_id', clientId)
        .not('request_type', 'is', null);

    if (requestStatus != null && requestStatus != 'all') {
      filterQuery = filterQuery.eq('request_status', requestStatus);
    }
    if (requestType != null && requestType != 'all') {
      filterQuery = filterQuery.eq('request_type', requestType);
    }
    if (department != null && department != 'all') {
      filterQuery = filterQuery.eq('department', department);
    }

    final data = await filterQuery.order('created_at', ascending: false);
    return (data as List)
        .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Request stats ─────────────────────────────────────────
  Future<Map<String, int>> getRequestStats(String clientId) async {
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (_) {}

    try {
      final results = await Future.wait([
        _supabase
            .from(AppConstants.tableTasks)
            .count()
            .eq('client_id', clientId)
            .not('request_type', 'is', null),
        _supabase
            .from(AppConstants.tableTasks)
            .count()
            .eq('client_id', clientId)
            .not('request_type', 'is', null)
            .eq('request_status', 'pending_approval'),
        _supabase
            .from(AppConstants.tableTasks)
            .count()
            .eq('client_id', clientId)
            .not('request_type', 'is', null)
            .eq('request_status', 'approved'),
        _supabase
            .from(AppConstants.tableTasks)
            .count()
            .eq('client_id', clientId)
            .not('request_type', 'is', null)
            .eq('request_status', 'rejected'),
      ]);

      final stats = {
        'total': results[0],
        'pending': results[1],
        'approved': results[2],
        'rejected': results[3],
      };

      // حفظ في الكاش
      if (prefs != null) {
        await CacheService.instance.saveJson(
          prefs,
          AppConstants.keyCacheDashboard,
          stats,
        );
      }
      return stats;
    } catch (e) {
      // محاولة قراءة الكاش عند انقطاع الشبكة
      if (prefs != null) {
        final cached = CacheService.instance.readJson(
          prefs,
          AppConstants.keyCacheDashboard,
        );
        if (cached != null) {
          return Map<String, int>.from(
            (cached as Map)
                .map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
          );
        }
      }
      rethrow;
    }
  }
}
