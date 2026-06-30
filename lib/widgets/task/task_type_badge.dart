import 'package:flutter/material.dart';

import '../../utils/status_utils.dart';

/// Badge showing task type (video / photo / editing / content / general)
class TaskTypeBadge extends StatelessWidget {
  final String type;
  final double fontSize;

  const TaskTypeBadge({super.key, required this.type, this.fontSize = 11});

  @override
  Widget build(BuildContext context) {
    final color = StatusUtils.taskTypeColor(type);
    final label = StatusUtils.taskTypeLabel(type);
    final icon = _icon(type);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: fontSize + 2, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  IconData _icon(String type) => switch (type) {
        'video' => Icons.videocam_rounded,
        'photo' => Icons.camera_alt_rounded,
        'editing' => Icons.edit_rounded,
        'content' => Icons.article_rounded,
        _ => Icons.layers_rounded,
      };
}

/// Badge showing task priority
class PriorityBadge extends StatelessWidget {
  final String priority;
  final double fontSize;

  const PriorityBadge({super.key, required this.priority, this.fontSize = 11});

  @override
  Widget build(BuildContext context) {
    final color = StatusUtils.priorityColor(priority);
    final label = StatusUtils.priorityLabel(priority);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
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
      ),
    );
  }
}
