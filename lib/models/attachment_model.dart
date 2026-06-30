class AttachmentModel {
  final String id;
  final String? taskId;
  final String fileUrl;
  final String? fileName;
  final String? fileType;
  final int? fileSize;
  final bool isFinal;
  final String? uploadedBy;
  final DateTime createdAt;

  const AttachmentModel({
    required this.id,
    this.taskId,
    required this.fileUrl,
    this.fileName,
    this.fileType,
    this.fileSize,
    this.isFinal = false,
    this.uploadedBy,
    required this.createdAt,
  });

  bool get isImage {
    final t = fileType?.toLowerCase() ?? '';
    final n = fileName?.toLowerCase() ?? '';
    final u = _urlPathLower;
    return t.startsWith('image/') ||
        n.endsWith('.jpg') ||
        n.endsWith('.jpeg') ||
        n.endsWith('.png') ||
        n.endsWith('.gif') ||
        n.endsWith('.webp') ||
        u.endsWith('.jpg') ||
        u.endsWith('.jpeg') ||
        u.endsWith('.png') ||
        u.endsWith('.gif') ||
        u.endsWith('.webp');
  }

  bool get isVideo {
    final t = fileType?.toLowerCase() ?? '';
    final n = fileName?.toLowerCase() ?? '';
    final u = _urlPathLower;
    return t.startsWith('video/') ||
        n.endsWith('.mp4') ||
        n.endsWith('.mov') ||
        n.endsWith('.avi') ||
        n.endsWith('.mkv') ||
        n.endsWith('.webm') ||
        u.endsWith('.mp4') ||
        u.endsWith('.mov') ||
        u.endsWith('.avi') ||
        u.endsWith('.mkv') ||
        u.endsWith('.webm');
  }

  bool get isPdf {
    final t = fileType?.toLowerCase() ?? '';
    final n = fileName?.toLowerCase() ?? '';
    return t == 'application/pdf' || n.endsWith('.pdf');
  }

  factory AttachmentModel.fromJson(Map<String, dynamic> json) =>
      AttachmentModel(
        id: json['id'] as String? ??
            (throw const FormatException('Missing attachment id')),
        taskId: json['task_id'] as String?,
        fileUrl: json['file_url'] as String? ?? '',
        fileName: json['file_name'] as String?,
        fileType: json['file_type'] as String?,
        fileSize: (json['file_size'] as num?)?.toInt(),
        isFinal: json['is_final'] as bool? ?? false,
        uploadedBy: json['uploaded_by'] as String?,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now(),
      );

  String get _urlPathLower {
    final uri = Uri.tryParse(fileUrl);
    return (uri?.path ?? fileUrl).toLowerCase();
  }
}
