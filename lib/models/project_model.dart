class ProjectModel {
  final String id;
  final String? clientId;
  final String name;
  final String? description;
  final String? status;
  final String? department;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? createdBy;
  final int taskCount;
  final int completedTaskCount;
  final DateTime createdAt;

  const ProjectModel({
    required this.id,
    this.clientId,
    required this.name,
    this.description,
    this.status,
    this.department,
    this.startDate,
    this.endDate,
    this.createdBy,
    this.taskCount = 0,
    this.completedTaskCount = 0,
    required this.createdAt,
  });

  double get progressPercentage =>
      taskCount > 0 ? (completedTaskCount / taskCount) * 100 : 0;

  factory ProjectModel.fromJson(Map<String, dynamic> json) => ProjectModel(
        id: json['id'] as String? ??
            (throw FormatException('Missing project id')),
        clientId: json['client_id'] as String?,
        name: json['name'] as String? ?? '',
        description: json['description'] as String?,
        status: json['status'] as String?,
        department: json['department'] as String?,
        startDate: json['start_date'] != null
            ? DateTime.tryParse(json['start_date'] as String)
            : null,
        endDate: json['end_date'] != null
            ? DateTime.tryParse(json['end_date'] as String)
            : null,
        createdBy: json['created_by'] as String?,
        taskCount: (json['total_tasks'] as num?)?.toInt() ?? 0,
        completedTaskCount: (json['completed_tasks'] as num?)?.toInt() ?? 0,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now(),
      );
}
