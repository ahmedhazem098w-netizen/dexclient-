import 'package:flutter/material.dart';

/// Status labels and colors for tasks, schedules, requests
class StatusUtils {
  StatusUtils._();

  // ── Task Status ─────────────────────────────────────────
  static String taskStatusLabel(String status, {bool isAr = true}) {
    if (isAr) {
      return switch (status) {
        'new' => 'جديدة',
        'in_progress' => 'جاري التنفيذ',
        'review' => 'قيد المراجعة الداخلية',
        'client_review' => 'في انتظار موافقتك ⭐',
        'client_revision' => 'تحتاج تعديل',
        'revision' => 'مراجعة',
        'approved' => 'معتمدة ✅',
        'completed' => 'مكتملة ✅',
        'rejected' => 'مرفوضة',
        _ => status,
      };
    }
    return switch (status) {
      'new' => 'New',
      'in_progress' => 'In Progress',
      'review' => 'Internal Review',
      'client_review' => 'Awaiting Your Approval ⭐',
      'client_revision' => 'Needs Revision',
      'revision' => 'Revision',
      'approved' => 'Approved ✅',
      'completed' => 'Completed ✅',
      'rejected' => 'Rejected',
      _ => status,
    };
  }

  static Color taskStatusColor(String status) {
    return switch (status) {
      'in_progress' => const Color(0xFFFACC15), // yellow
      'review' => const Color(0xFF3B82F6), // blue
      'client_review' => const Color(0xFF8B5CF6), // violet
      'client_revision' => const Color(0xFFF97316), // orange
      'approved' || 'completed' => const Color(0xFF22C55E), // green
      'rejected' => const Color(0xFFEF4444), // red
      _ => const Color(0xFF6B7280), // gray
    };
  }

  // ── Priority ─────────────────────────────────────────────
  static String priorityLabel(String priority, {bool isAr = true}) {
    if (isAr) {
      return switch (priority) {
        'low' => 'منخفض',
        'medium' => 'متوسط',
        'high' => 'عالي',
        'urgent' => 'عاجل',
        _ => priority,
      };
    }
    return switch (priority) {
      'low' => 'Low',
      'medium' => 'Medium',
      'high' => 'High',
      'urgent' => 'Urgent',
      _ => priority,
    };
  }

  static Color priorityColor(String priority) {
    return switch (priority) {
      'low' => const Color(0xFF6B7280),
      'medium' => const Color(0xFFFACC15),
      'high' => const Color(0xFFF97316),
      'urgent' => const Color(0xFFEF4444),
      _ => const Color(0xFF6B7280),
    };
  }

  // ── Task Type ─────────────────────────────────────────────
  static String taskTypeLabel(String type, {bool isAr = true}) {
    if (isAr) {
      return switch (type) {
        'video' => 'فيديو',
        'photo' => 'تصوير',
        'editing' => 'مونتاج',
        'content' => 'محتوى',
        'general' => 'عام',
        _ => type,
      };
    }
    return switch (type) {
      'video' => 'Video',
      'photo' => 'Photo',
      'editing' => 'Editing',
      'content' => 'Content',
      'general' => 'General',
      _ => type,
    };
  }

  static Color taskTypeColor(String type) {
    return switch (type) {
      'video' => const Color(0xFF8B5CF6), // violet
      'photo' => const Color(0xFF06B6D4), // cyan
      'editing' => const Color(0xFFF59E0B), // amber
      'content' => const Color(0xFF6366F1), // indigo
      _ => const Color(0xFF6B7280), // gray
    };
  }

  // ── Request Status ────────────────────────────────────────
  static String requestStatusLabel(String status, {bool isAr = true}) {
    if (isAr) {
      return switch (status) {
        'pending_approval' => 'معلقة',
        'approved' => 'موافق عليها',
        'rejected' => 'مرفوضة',
        _ => status,
      };
    }
    return switch (status) {
      'pending_approval' => 'Pending',
      'approved' => 'Approved',
      'rejected' => 'Rejected',
      _ => status,
    };
  }

  static Color requestStatusColor(String status) {
    return switch (status) {
      'pending_approval' => const Color(0xFFFACC15),
      'approved' => const Color(0xFF22C55E),
      'rejected' => const Color(0xFFEF4444),
      _ => const Color(0xFF6B7280),
    };
  }

  // ── Schedule Status ────────────────────────────────────────
  static String scheduleStatusLabel(String status, {bool isAr = true}) {
    if (isAr) {
      return switch (status) {
        'scheduled' => 'مُجدول',
        'in_progress' => 'قيد التنفيذ',
        'completed' => 'مكتمل',
        'cancelled' => 'ملغي',
        _ => status,
      };
    }
    return switch (status) {
      'scheduled' => 'Scheduled',
      'in_progress' => 'In Progress',
      'completed' => 'Completed',
      'cancelled' => 'Cancelled',
      _ => status,
    };
  }

  static Color scheduleStatusColor(String status) {
    return switch (status) {
      'scheduled' => const Color(0xFF6B7280),
      'in_progress' => const Color(0xFFFACC15),
      'completed' => const Color(0xFF22C55E),
      'cancelled' => const Color(0xFFEF4444),
      _ => const Color(0xFF6B7280),
    };
  }

  // ── Project Status ─────────────────────────────────────────
  static String projectStatusLabel(String status, {bool isAr = true}) {
    if (isAr) {
      return switch (status) {
        'active' => 'نشط',
        'completed' => 'مكتمل',
        'on_hold' => 'موقوف',
        'cancelled' => 'ملغي',
        _ => status,
      };
    }
    return switch (status) {
      'active' => 'Active',
      'completed' => 'Completed',
      'on_hold' => 'On Hold',
      'cancelled' => 'Cancelled',
      _ => status,
    };
  }

  static Color projectStatusColor(String status) {
    return switch (status) {
      'active' => const Color(0xFF22C55E),
      'completed' => const Color(0xFF3B82F6),
      'on_hold' => const Color(0xFFF59E0B),
      'cancelled' => const Color(0xFFEF4444),
      _ => const Color(0xFF6B7280),
    };
  }
}
