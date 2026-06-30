import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/project_model.dart';
import '../services/project_service.dart';
import 'client_provider.dart';

// ── Service provider ──────────────────────────────────────
final projectServiceProvider =
    Provider<ProjectService>((ref) => ProjectService());

// ── Projects list ─────────────────────────────────────────
final clientProjectsProvider =
    FutureProvider.autoDispose<List<ProjectModel>>((ref) async {
  final clientId = await ref.watch(clientIdProvider.future);
  if (clientId == null) return [];
  return ref.read(projectServiceProvider).getClientProjects(clientId);
});

// ── Project details (project + tasks) ─────────────────────
final projectDetailsProvider = FutureProvider.autoDispose
    .family<ProjectWithTasks?, String>((ref, projectId) async {
  final clientId = await ref.watch(clientIdProvider.future);
  if (clientId == null) return null;
  return ref
      .read(projectServiceProvider)
      .getProjectDetails(clientId, projectId);
});
