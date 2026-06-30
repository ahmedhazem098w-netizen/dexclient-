import 'package:flutter/material.dart';

/// File type detection and utilities
enum FileCategory { image, video, pdf, document, audio, archive, other }

class FileUtils {
  FileUtils._();

  static FileCategory categoryFromType(String? fileType, {String? fileName}) {
    final t = (fileType ?? '').toLowerCase();
    final n = (fileName ?? '').toLowerCase();

    // Image
    if (t.startsWith('image/') ||
        _hasExt(n, ['jpg', 'jpeg', 'png', 'gif', 'webp', 'svg', 'heic'])) {
      return FileCategory.image;
    }
    // Video
    if (t.startsWith('video/') ||
        _hasExt(n, ['mp4', 'mov', 'avi', 'mkv', 'webm', '3gp'])) {
      return FileCategory.video;
    }
    // PDF
    if (t.contains('pdf') || n.endsWith('.pdf')) return FileCategory.pdf;
    // Audio
    if (t.startsWith('audio/') ||
        _hasExt(n, ['mp3', 'wav', 'ogg', 'm4a', 'aac'])) {
      return FileCategory.audio;
    }
    // Archive
    if (_hasExt(n, ['zip', 'rar', '7z', 'tar', 'gz'])) {
      return FileCategory.archive;
    }
    // Document
    if (_hasExt(
        n, ['doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt', 'csv'])) {
      return FileCategory.document;
    }
    return FileCategory.other;
  }

  static bool _hasExt(String name, List<String> exts) =>
      exts.any((e) => name.endsWith('.$e'));

  static bool isImage(String? fileType, {String? fileName}) =>
      categoryFromType(fileType, fileName: fileName) == FileCategory.image;

  static bool isVideo(String? fileType, {String? fileName}) =>
      categoryFromType(fileType, fileName: fileName) == FileCategory.video;

  static IconData iconFromType(String? fileType, {String? fileName}) {
    return switch (categoryFromType(fileType, fileName: fileName)) {
      FileCategory.image => Icons.image_rounded,
      FileCategory.video => Icons.videocam_rounded,
      FileCategory.pdf => Icons.picture_as_pdf_rounded,
      FileCategory.audio => Icons.audiotrack_rounded,
      FileCategory.archive => Icons.folder_zip_rounded,
      FileCategory.document => Icons.description_rounded,
      FileCategory.other => Icons.attach_file_rounded,
    };
  }

  static Color colorFromType(String? fileType, {String? fileName}) {
    return switch (categoryFromType(fileType, fileName: fileName)) {
      FileCategory.image => const Color(0xFF3B82F6),
      FileCategory.video => const Color(0xFF8B5CF6),
      FileCategory.pdf => const Color(0xFFEF4444),
      FileCategory.audio => const Color(0xFF22C55E),
      FileCategory.archive => const Color(0xFFF59E0B),
      FileCategory.document => const Color(0xFF6366F1),
      FileCategory.other => const Color(0xFF6B7280),
    };
  }

  /// Human-readable file size
  static String formatSize(int? bytes) {
    if (bytes == null || bytes <= 0) return '';
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)}GB';
  }

  /// Extract filename from a URL (last path segment)
  static String nameFromUrl(String url, {String? fallback}) {
    try {
      final segments = Uri.parse(url).pathSegments;
      return segments.isNotEmpty
          ? Uri.decodeComponent(segments.last)
          : (fallback ?? 'ملف');
    } catch (_) {
      return fallback ?? 'ملف';
    }
  }
}
