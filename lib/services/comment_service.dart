import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_constants.dart';
import '../models/comment_model.dart';

class CommentService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Fetch all comments for a task, ordered oldest first
  Future<List<CommentModel>> getTaskComments(String taskId) async {
    final data = await _supabase
        .from(AppConstants.tableComments)
        .select('*, user:users(id, name, avatar_url)')
        .eq('task_id', taskId)
        .order('created_at', ascending: true);

    return (data as List)
        .map((e) => CommentModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
