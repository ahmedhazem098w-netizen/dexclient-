import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_constants.dart';
import '../models/attachment_model.dart';

class AttachmentService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Fetch all attachments for a task
  Future<List<AttachmentModel>> getTaskAttachments(String taskId) async {
    final data = await _supabase
        .from(AppConstants.tableAttachments)
        .select(
          'id, file_url, file_name, file_type, file_size, '
          'uploaded_by, is_final, created_at, task_id',
        )
        .eq('task_id', taskId)
        .order('created_at', ascending: false);

    return (data as List)
        .map((e) => AttachmentModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
