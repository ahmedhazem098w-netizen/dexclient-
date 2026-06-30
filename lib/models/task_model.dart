import 'attachment_model.dart';
import 'comment_model.dart';

class TaskModel {
  final String id;
  final String? projectId;
  final String? projectName;
  final String title;
  final String? description;
  final String status;
  final String priority;
  final String? department;
  final String? taskType;
  final String? workflowStage;
  final String? assignedTo;
  final String? assignedUserName;
  final String? assignedUserAvatarUrl;
  final String? createdBy;
  final String? creatorName;
  final String? creatorAvatarUrl;
  final String? clientId;
  final bool visibleToClient;
  final String? deadline;
  final String? clientFeedback;
  final String? revisionNotes;
  final String? rejectionReason;
  final String? requestType;
  final String? requestStatus;
  final String? companyName;
  final String? submissionNote;
  final DateTime? approvedAt;
  final List<AttachmentModel> attachments;
  final List<CommentModel> comments;
  final int attachmentCount;
  final int commentCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TaskModel({
    required this.id,
    this.projectId,
    this.projectName,
    required this.title,
    this.description,
    required this.status,
    required this.priority,
    this.department,
    this.taskType,
    this.workflowStage,
    this.assignedTo,
    this.assignedUserName,
    this.assignedUserAvatarUrl,
    this.createdBy,
    this.creatorName,
    this.creatorAvatarUrl,
    this.clientId,
    this.visibleToClient = false,
    this.deadline,
    this.clientFeedback,
    this.revisionNotes,
    this.rejectionReason,
    this.requestType,
    this.requestStatus,
    this.companyName,
    this.submissionNote,
    this.approvedAt,
    this.attachments = const [],
    this.comments = const [],
    this.attachmentCount = 0,
    this.commentCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isOverdue {
    if (deadline == null) return false;
    final dl = DateTime.tryParse(deadline!);
    if (dl == null) return false;
    return dl.isBefore(DateTime.now()) &&
        status != 'approved' &&
        status != 'completed';
  }

  bool get canReview => status == 'client_review';
  bool get isRequest => requestType != null;

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    // attachments can be:
    //   - a List of full objects   → parse as AttachmentModel
    //   - a List of count objects  → [{"count": N}] from Supabase relation-count
    //   - a Map with "count" key   → legacy shape (never actually returned)
    List<AttachmentModel> attachments = [];
    int attachmentCount = 0;
    final rawAttachments = json['attachments'];
    if (rawAttachments is List) {
      if (rawAttachments.isNotEmpty &&
          rawAttachments[0] is Map &&
          (rawAttachments[0] as Map).containsKey('count') &&
          !(rawAttachments[0] as Map).containsKey('id')) {
        // Supabase relation-count shape: [{"count": N}]
        attachmentCount =
            ((rawAttachments[0] as Map)['count'] as num?)?.toInt() ?? 0;
      } else {
        // Full attachment objects
        attachments =
            rawAttachments.map((a) => AttachmentModel.fromJson(a)).toList();
        attachmentCount = attachments.length;
      }
    }

    List<CommentModel> comments = [];
    int commentCount = 0;
    final rawComments = json['comments'];
    if (rawComments is List) {
      if (rawComments.isNotEmpty &&
          rawComments[0] is Map &&
          (rawComments[0] as Map).containsKey('count') &&
          !(rawComments[0] as Map).containsKey('id')) {
        // Supabase relation-count shape: [{"count": N}]
        commentCount = ((rawComments[0] as Map)['count'] as num?)?.toInt() ?? 0;
      } else {
        // Full comment objects
        comments = rawComments.map((c) => CommentModel.fromJson(c)).toList();
        commentCount = comments.length;
      }
    }

    return TaskModel(
      id: json['id'] as String? ?? (throw FormatException('Missing task id')),
      projectId: json['project_id'] as String?,
      projectName:
          (json['project'] as Map<String, dynamic>?)?['name'] as String?,
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      status: json['status'] as String? ?? 'new',
      priority: json['priority'] as String? ?? 'medium',
      department: json['department'] as String?,
      taskType: json['task_type'] as String?,
      workflowStage: json['workflow_stage'] as String?,
      assignedTo: json['assigned_to'] as String?,
      assignedUserName:
          (json['assigned_user'] as Map<String, dynamic>?)?['name'] as String?,
      assignedUserAvatarUrl: (json['assigned_user']
          as Map<String, dynamic>?)?['avatar_url'] as String?,
      createdBy: json['created_by'] as String?,
      creatorName:
          (json['creator'] as Map<String, dynamic>?)?['name'] as String?,
      creatorAvatarUrl:
          (json['creator'] as Map<String, dynamic>?)?['avatar_url'] as String?,
      clientId: json['client_id'] as String?,
      visibleToClient: (json['visible_to_client'] as bool?) ?? false,
      deadline: json['deadline'] as String?,
      clientFeedback: json['client_feedback'] as String?,
      revisionNotes: json['revision_notes'] as String?,
      rejectionReason: json['rejection_reason'] as String?,
      requestType: json['request_type'] as String?,
      requestStatus: json['request_status'] as String?,
      companyName: json['company_name'] as String?,
      submissionNote: json['submission_note'] as String?,
      approvedAt: json['approved_at'] != null
          ? DateTime.tryParse(json['approved_at'] as String)
          : null,
      attachments: attachments,
      comments: comments,
      attachmentCount: attachmentCount,
      commentCount: commentCount,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }
}
