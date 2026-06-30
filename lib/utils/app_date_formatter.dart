import 'package:intl/intl.dart';

/// Date/time formatting utilities
/// NOTE: Uses 'app_date_formatter' as name to avoid conflict with Flutter's
/// built-in DateUtils class.
class AppDateFormatter {
  AppDateFormatter._();

  // ── Full date: "20 أبريل 2026" / "20 April 2026" ─────────
  static String formatDate(DateTime? date, {bool isAr = true}) {
    if (date == null) return '';
    return DateFormat('d MMMM yyyy', isAr ? 'ar' : 'en').format(date);
  }

  // ── Date + Time: "20 أبريل 2026 - 03:30 م" ───────────────
  static String formatDateTime(DateTime? date, {bool isAr = true}) {
    if (date == null) return '';
    return DateFormat('d MMMM yyyy - hh:mm a', isAr ? 'ar' : 'en').format(date);
  }

  // ── Parse ISO string then format ──────────────────────────
  static String formatIso(String? iso, {bool isAr = true}) {
    if (iso == null || iso.isEmpty) return '';
    final date = DateTime.tryParse(iso);
    return formatDate(date, isAr: isAr);
  }

  // ── Time only: "03:30 م" ──────────────────────────────────
  /// [timeStr] can be "15:30:00" or "15:30"
  static String formatTime(String? timeStr, {bool isAr = true}) {
    if (timeStr == null || timeStr.isEmpty) return '';
    try {
      final parts = timeStr.split(':');
      final h = int.parse(parts[0]);
      final m = int.parse(parts[1]);
      return DateFormat('hh:mm a', isAr ? 'ar' : 'en')
          .format(DateTime(2000, 1, 1, h, m));
    } catch (_) {
      return timeStr;
    }
  }

  // ── Time-ago / relative time ──────────────────────────────
  static String timeAgo(DateTime? date, {bool isAr = true}) {
    if (date == null) return '';
    final diff = DateTime.now().difference(date);

    if (isAr) {
      if (diff.inSeconds < 60) return 'الآن';
      if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
      if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
      if (diff.inDays < 7) return 'منذ ${diff.inDays} يوم';
      return formatDate(date, isAr: true);
    }
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return formatDate(date, isAr: false);
  }

  // ── Deadline countdown label ──────────────────────────────
  /// Returns null if deadline is more than 7 days away (no label needed)
  static String? countdownLabel(String? deadlineIso, {bool isAr = true}) {
    if (deadlineIso == null || deadlineIso.isEmpty) return null;
    final deadline = DateTime.tryParse(deadlineIso);
    if (deadline == null) return null;
    final diff = deadline.difference(DateTime.now());

    if (diff.isNegative) {
      final days = diff.inDays.abs();
      return isAr ? 'متأخر $days يوم' : '${days}d overdue';
    }
    if (diff.inDays == 0) return isAr ? 'اليوم' : 'Today';
    if (diff.inDays == 1) return isAr ? 'غداً' : 'Tomorrow';
    if (diff.inDays < 7) {
      return isAr ? 'خلال ${diff.inDays} أيام' : 'In ${diff.inDays} days';
    }
    return null;
  }

  // ── Month + Year: "أبريل 2026" ───────────────────────────
  static String formatMonthYear(DateTime date, {bool isAr = true}) {
    return DateFormat('MMMM yyyy', isAr ? 'ar' : 'en').format(date);
  }

  // ── Short date for calendar grids: "20" ──────────────────
  static String dayOfMonth(DateTime date) => date.day.toString();
}
