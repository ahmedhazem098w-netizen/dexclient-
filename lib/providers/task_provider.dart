import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/task_model.dart';
import '../services/task_service.dart';
import 'client_provider.dart';

// ── Service provider ──────────────────────────────────────
final taskServiceProvider = Provider<TaskService>((ref) => TaskService());

// ── Tasks for review (Dashboard quick list) ───────────────
final tasksForReviewProvider =
    FutureProvider.autoDispose<List<TaskModel>>((ref) async {
  final clientId = await ref.watch(clientIdProvider.future);
  if (clientId == null) return [];
  return ref.read(taskServiceProvider).getTasksForReview(clientId);
});

// ── Client revisions list ─────────────────────────────────
final clientRevisionsProvider =
    FutureProvider.autoDispose<List<TaskModel>>((ref) async {
  final clientId = await ref.watch(clientIdProvider.future);
  if (clientId == null) return [];
  return ref.read(taskServiceProvider).getClientRevisions(clientId);
});

// ── Task stats ────────────────────────────────────────────
final taskStatsProvider =
    FutureProvider.autoDispose<TaskStatsResult>((ref) async {
  final clientId = await ref.watch(clientIdProvider.future);
  if (clientId == null) {
    return const TaskStatsResult(
        total: 0, inProgress: 0, overdue: 0, completedOrApproved: 0);
  }
  return ref.read(taskServiceProvider).getClientTaskStats(clientId);
});

// ── Request stats ─────────────────────────────────────────
final requestStatsProvider =
    FutureProvider.autoDispose<Map<String, int>>((ref) async {
  final clientId = await ref.watch(clientIdProvider.future);
  if (clientId == null) return {};
  return ref.read(taskServiceProvider).getRequestStats(clientId);
});

// ── Paginated task list ────────────────────────────────────
class TaskListParams {
  final TaskFilters filters;
  final int page;

  const TaskListParams({
    this.filters = const TaskFilters(),
    this.page = 1,
  });

  @override
  bool operator ==(Object other) =>
      other is TaskListParams && other.filters == filters && other.page == page;

  @override
  int get hashCode => Object.hash(filters, page);
}

final taskListProvider = FutureProvider.autoDispose
    .family<TaskListResult, TaskListParams>((ref, params) async {
  final clientId = await ref.watch(clientIdProvider.future);
  if (clientId == null) return const TaskListResult(tasks: [], totalCount: 0);
  return ref.read(taskServiceProvider).getClientTasks(
        clientId,
        filters: params.filters,
        page: params.page,
      );
});

// ── Single task details ───────────────────────────────────
final taskDetailsProvider =
    FutureProvider.autoDispose.family<TaskModel?, String>((ref, taskId) async {
  final clientId = await ref.watch(clientIdProvider.future);
  if (clientId == null) return null;
  return ref.read(taskServiceProvider).getTaskDetails(clientId, taskId);
});

// ── Client requests list ──────────────────────────────────
class RequestListParams {
  final String? requestStatus;
  final String? requestType;
  final String? department;

  const RequestListParams({
    this.requestStatus,
    this.requestType,
    this.department,
  });

  @override
  bool operator ==(Object other) =>
      other is RequestListParams &&
      other.requestStatus == requestStatus &&
      other.requestType == requestType &&
      other.department == department;

  @override
  int get hashCode => Object.hash(requestStatus, requestType, department);
}

final requestListProvider = FutureProvider.autoDispose
    .family<List<TaskModel>, RequestListParams>((ref, params) async {
  final clientId = await ref.watch(clientIdProvider.future);
  if (clientId == null) return [];
  return ref.read(taskServiceProvider).getClientRequests(
        clientId,
        requestStatus: params.requestStatus,
        requestType: params.requestType,
        department: params.department,
      );
});

// ── Approve / Reject notifiers ────────────────────────────

class ApproveTaskNotifier extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> approve(String taskId, {String? feedback}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () =>
          ref.read(taskServiceProvider).approveTask(taskId, feedback: feedback),
    );
    if (!state.hasError) {
      // Invalidate all providers that depend on task status
      ref.invalidate(tasksForReviewProvider);
      ref.invalidate(taskStatsProvider);
      ref.invalidate(taskDetailsProvider(taskId));
      ref.invalidate(clientRevisionsProvider);
    }
  }
}

final approveTaskProvider =
    AsyncNotifierProvider.autoDispose<ApproveTaskNotifier, void>(
  ApproveTaskNotifier.new,
);

class RejectTaskNotifier extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> reject(String taskId, String notes) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(taskServiceProvider).rejectTask(taskId, notes),
    );
    if (!state.hasError) {
      ref.invalidate(tasksForReviewProvider);
      ref.invalidate(clientRevisionsProvider);
      ref.invalidate(taskStatsProvider);
      ref.invalidate(taskDetailsProvider(taskId));
    }
  }
}

final rejectTaskProvider =
    AsyncNotifierProvider.autoDispose<RejectTaskNotifier, void>(
  RejectTaskNotifier.new,
);

class CreateRequestNotifier extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> create({
    required String title,
    required String description,
    String? department,
    String? taskType,
    String requestType = 'new_task',
    String? projectId,
    DateTime? deadline,
  }) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final clientId = await ref.read(clientIdProvider.future);
      if (clientId == null) throw Exception('لم يتم العثور على بيانات العميل');

      final uid = Supabase.instance.client.auth.currentUser?.id;
      if (uid == null) throw Exception('يجب تسجيل الدخول أولاً');

      await ref.read(taskServiceProvider).createClientRequest(
            clientId: clientId,
            createdBy: uid,
            title: title,
            description: description,
            department: department,
            taskType: taskType,
            requestType: requestType,
            projectId: projectId,
            deadline: deadline,
          );
    });
    if (!state.hasError) {
      ref.invalidate(requestStatsProvider);
      ref.invalidate(taskStatsProvider);
      ref.invalidate(requestListProvider);
    }
  }
}

final createRequestProvider =
    AsyncNotifierProvider.autoDispose<CreateRequestNotifier, void>(
  CreateRequestNotifier.new,
);
