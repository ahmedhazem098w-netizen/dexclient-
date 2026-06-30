import 'package:flutter/material.dart';

import '../../config/app_colors.dart';

/// أيقونة ولون كل نوع إشعار — مطابق للخطة (§5.9 + §5.1)
class NotificationTypeIcon {
  NotificationTypeIcon._();

  static IconData getIcon(String? type) {
    switch (type) {
      case 'task_approved':
      case 'task_completed':
        return Icons.task_alt_rounded;
      case 'task_review':
      case 'task':
        return Icons.rate_review_rounded;
      case 'task_rejected':
        return Icons.cancel_rounded;
      case 'task_revision':
        return Icons.edit_rounded;
      case 'treasury':
      case 'transaction':
        return Icons.account_balance_wallet_rounded;
      case 'client_account':
        return Icons.manage_accounts_rounded;
      case 'package':
        return Icons.card_membership_rounded;
      case 'project':
        return Icons.folder_open_rounded;
      case 'schedule':
        return Icons.event_rounded;
      case 'chat':
        return Icons.chat_bubble_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  static Color getColor(String? type) {
    switch (type) {
      case 'task_approved':
      case 'task_completed':
        return AppColors.success;
      case 'task_review':
      case 'task':
        return AppColors.nebulaPurple;
      case 'task_rejected':
        return AppColors.error;
      case 'task_revision':
        return AppColors.warning;
      case 'treasury':
      case 'transaction':
        return AppColors.success;
      case 'client_account':
      case 'package':
        return AppColors.info;
      case 'project':
        return AppColors.cyan;
      case 'schedule':
        return AppColors.warning;
      case 'chat':
        return AppColors.spaceBright;
      default:
        return AppColors.primary;
    }
  }
}
