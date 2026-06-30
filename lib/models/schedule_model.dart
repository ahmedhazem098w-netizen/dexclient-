enum ClientApprovalStatus {
  notRequired('not_required'),
  pending('pending'),
  approved('approved'),
  rejected('rejected');

  const ClientApprovalStatus(this.value);

  final String value;

  static ClientApprovalStatus fromJson(Object? value) {
    final raw = value?.toString();
    for (final status in ClientApprovalStatus.values) {
      if (status.value == raw) return status;
    }
    return ClientApprovalStatus.notRequired;
  }
}

class ScheduleModel {
  final String id;
  final String department;
  final String? clientId;
  final String? projectId;
  final String? taskId;
  final List<String> assignedMembers;
  final String companyName;
  final String title;
  final String? description;
  final String scheduledDate;
  final String startTime;
  final String? endTime;
  final String? location;
  final String status;
  final String? notes;
  final String scheduleType;
  final List<Map<String, dynamic>> links;
  final List<String> images;
  final ClientApprovalStatus clientApprovalStatus;
  final String? clientRejectionReason;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ScheduleModel({
    required this.id,
    required this.department,
    this.clientId,
    this.projectId,
    this.taskId,
    this.assignedMembers = const [],
    required this.companyName,
    required this.title,
    this.description,
    required this.scheduledDate,
    required this.startTime,
    this.endTime,
    this.location,
    required this.status,
    this.notes,
    required this.scheduleType,
    this.links = const [],
    this.images = const [],
    this.clientApprovalStatus = ClientApprovalStatus.notRequired,
    this.clientRejectionReason,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) => ScheduleModel(
        id: json['id'] as String? ??
            (throw const FormatException('Missing schedule id')),
        department: json['department'] as String? ?? 'photography',
        clientId: json['client_id'] as String?,
        projectId: json['project_id'] as String?,
        taskId: json['task_id'] as String?,
        assignedMembers: _parseAssignedMembers(json['assigned_members']),
        companyName: json['company_name'] as String? ?? '',
        title: json['title'] as String? ?? '',
        description: json['description'] as String?,
        scheduledDate: json['scheduled_date'] as String? ?? '',
        startTime: json['start_time'] as String? ?? '',
        endTime: json['end_time'] as String?,
        location: json['location'] as String?,
        status: json['status'] as String? ?? 'scheduled',
        notes: json['notes'] as String?,
        scheduleType: json['schedule_type'] as String? ?? 'post',
        links: (json['links'] as List?)
                ?.map((l) => Map<String, dynamic>.from(l as Map))
                .toList() ??
            [],
        images: (json['images'] as List?)?.cast<String>() ?? [],
        clientApprovalStatus: ClientApprovalStatus.fromJson(
          json['client_approval_status'],
        ),
        clientRejectionReason: json['client_rejection_reason'] as String?,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now(),
        updatedAt: json['updated_at'] != null
            ? DateTime.parse(json['updated_at'] as String)
            : DateTime.now(),
      );

  static List<String> _parseAssignedMembers(Object? value) {
    if (value is! List) return const [];

    return value
        .map((member) {
          if (member is String) return member;
          if (member is Map) {
            final id = member['id'] ?? member['user_id'];
            if (id is String) return id;
          }
          return null;
        })
        .whereType<String>()
        .where((id) => id.trim().isNotEmpty)
        .toList(growable: false);
  }
}
