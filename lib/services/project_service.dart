import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_constants.dart';
import '../models/project_model.dart';
import '../models/task_model.dart';

class ProjectWithTasks {
  final ProjectModel project;
  final List<TaskModel> tasks;

  const ProjectWithTasks({required this.project, required this.tasks});
}

class ProjectService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Fetch all projects for a client with task counts
  /// Uses the client_projects_summary view if available; falls back to raw query
  Future<List<ProjectModel>> getClientProjects(String clientId) async {
    try {
      final data = await _supabase
          .from(AppConstants.viewClientProjectsSummary)
          .select('*')
          .eq('client_id', clientId)
          .order('created_at', ascending: false);

      return (data as List)
          .map((e) => ProjectModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Fallback: raw query with task count via subquery
      final data = await _supabase
          .from(AppConstants.tableProjects)
          .select('*, tasks(count)')
          .eq('client_id', clientId)
          .order('created_at', ascending: false);

      return (data as List).map((e) {
        final map = Map<String, dynamic>.from(e as Map);
        // Flatten count from nested tasks object
        final tasksList = map['tasks'];
        if (tasksList is List && tasksList.isNotEmpty) {
          map['total_tasks'] = tasksList[0]['count'] ?? 0;
        }
        map.remove('tasks');
        return ProjectModel.fromJson(map);
      }).toList();
    }
  }

  /// Fetch single project with full task list
  Future<ProjectWithTasks?> getProjectDetails(
    String clientId,
    String projectId,
  ) async {
    final projectData = await _supabase
        .from(AppConstants.tableProjects)
        .select('*')
        .eq('id', projectId)
        .eq('client_id', clientId)
        .maybeSingle();

    if (projectData == null) return null;

    final tasksData = await _supabase
        .from(AppConstants.tableTasks)
        .select(
          '*, '
          'assigned_user:users!tasks_assigned_to_fkey(id, name, avatar_url), '
          'creator:users!tasks_created_by_fkey(id, name, avatar_url), '
          'attachments(count), comments(count)',
        )
        .eq('project_id', projectId)
        .eq('client_id', clientId)
        .order('created_at', ascending: false);

    final project = ProjectModel.fromJson(projectData);
    final tasks = (tasksData as List)
        .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return ProjectWithTasks(project: project, tasks: tasks);
  }
}
