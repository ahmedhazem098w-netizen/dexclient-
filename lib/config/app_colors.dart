import 'package:flutter/material.dart';

/// ألوان تطبيق DEX — مشتقة من globals.css في dex-erp
class AppColors {
  AppColors._();

  // ── Brand Colors ────────────────────────────────────────
  /// خلفية رئيسية — #022026
  static const Color background = Color(0xFF022026);

  /// لون أساسي ذهبي — hsl(50 96% 48%) ≈ #F2CB05
  static const Color primary = Color(0xFFF2CB05);

  /// نص على الـ primary
  static const Color primaryForeground = Color(0xFF022026);

  /// ثانوي — hsl(193 40% 15%)
  static const Color secondary = Color(0xFF132E35);

  /// نص على الثانوي
  static const Color secondaryForeground = Color(0xFFFFFFFF);

  // ── Space Palette ────────────────────────────────────────
  /// space-void: rgb(2 32 38)
  static const Color spaceVoid = Color(0xFF022026);

  /// space-deep: rgb(5 45 55)
  static const Color spaceDeep = Color(0xFF052D37);

  /// space-mid: rgb(10 60 70)
  static const Color spaceMid = Color(0xFF0A3C46);

  /// space-bright: rgb(35 150 160)
  static const Color spaceBright = Color(0xFF2396A0);

  // ── Accent Colors ────────────────────────────────────────
  /// amber-primary: rgb(242 203 5)
  static const Color amber = Color(0xFFF2CB05);

  /// amber-glow: rgb(255 230 100)
  static const Color amberGlow = Color(0xFFFFE664);

  /// cyan-accent: rgb(34 211 238)
  static const Color cyan = Color(0xFF22D3EE);

  /// nebula-purple: rgb(147 51 234)
  static const Color nebulaPurple = Color(0xFF9333EA);

  /// nebula-pink: rgb(236 72 153)
  static const Color nebulaPink = Color(0xFFEC4899);

  // ── Semantic Colors ──────────────────────────────────────
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // ── Surface Colors ───────────────────────────────────────
  static const Color card = Color(0xFF0A1F24);
  static const Color border = Color(0xFF1E3A40);
  static const Color input = Color(0xFF1E3A40);
  static const Color muted = Color(0xFF132E35);
  static const Color mutedForeground = Color(0xFF7FA8B0);

  // ── Text Colors ──────────────────────────────────────────
  static const Color foreground = Color(0xFFFFFFFF);
  static const Color foregroundMuted = Color(0xFFB0CDD4);

  // ── Dark Mode Surface ────────────────────────────────────
  static const Color darkBackground = Color(0xFF011318);
  static const Color darkCard = Color(0xFF071A1F);

  // ── Task Status Colors ───────────────────────────────────
  static const Color statusInProgress = Color(0xFFF59E0B);
  static const Color statusReview = Color(0xFF3B82F6);
  static const Color statusClientReview = Color(0xFF9333EA);
  static const Color statusClientRevision = Color(0xFFF97316);
  static const Color statusCompleted = Color(0xFF22C55E);
  static const Color statusApproved = Color(0xFF22C55E);
  static const Color statusNew = Color(0xFF6B7280);
  static const Color statusRejected = Color(0xFFEF4444);

  // ── Task Type Colors ─────────────────────────────────────
  static const Color typeVideo = Color(0xFF9333EA);
  static const Color typePhoto = Color(0xFF06B6D4);
  static const Color typeEditing = Color(0xFFF59E0B);
  static const Color typeContent = Color(0xFF6366F1);
  static const Color typeGeneral = Color(0xFF6B7280);

  // ── Priority Colors ──────────────────────────────────────
  static const Color priorityLow = Color(0xFF22C55E);
  static const Color priorityMedium = Color(0xFFF59E0B);
  static const Color priorityHigh = Color(0xFFF97316);
  static const Color priorityUrgent = Color(0xFFEF4444);

  // ── Notification Type Colors ─────────────────────────────
  static const Color notifTask = Color(0xFF22C55E);
  static const Color notifTaskReview = Color(0xFF9333EA);
  static const Color notifTaskRejected = Color(0xFFEF4444);
  static const Color notifTreasury = Color(0xFFF2CB05);
  static const Color notifAccount = Color(0xFF3B82F6);
  static const Color notifProject = Color(0xFF6366F1);
  static const Color notifSchedule = Color(0xFFF59E0B);
  static const Color notifChat = Color(0xFF06B6D4);
}
