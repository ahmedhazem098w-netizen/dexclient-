import 'package:flutter/material.dart';

import '../../utils/status_utils.dart';

/// Badge showing task status — used in cards and details
class TaskStatusBadge extends StatelessWidget {
  final String status;
  final double fontSize;

  const TaskStatusBadge({super.key, required this.status, this.fontSize = 11});

  @override
  Widget build(BuildContext context) {
    final color = StatusUtils.taskStatusColor(status);
    final label = StatusUtils.taskStatusLabel(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
