import 'package:flutter/material.dart';
import 'package:task_master/constants/colors.dart';
import 'package:task_master/models/todo.dart';

/// Presentation (icon + color) for each [TaskCategory].
extension TaskCategoryUi on TaskCategory {
  IconData get icon => switch (this) {
        TaskCategory.personal => Icons.person_outline,
        TaskCategory.work => Icons.work_outline,
        TaskCategory.shopping => Icons.shopping_bag_outlined,
        TaskCategory.health => Icons.favorite_border,
        TaskCategory.study => Icons.school_outlined,
        TaskCategory.other => Icons.label_outline,
      };

  Color get color => switch (this) {
        TaskCategory.personal => tdgreen,
        TaskCategory.work => tDBlue,
        TaskCategory.shopping => const Color(0xFFF4A261),
        TaskCategory.health => const Color(0xFFE76F9B),
        TaskCategory.study => const Color(0xFF9B8BD4),
        TaskCategory.other => tDGray,
      };
}

/// Presentation color for each [TaskPriority].
extension TaskPriorityUi on TaskPriority {
  Color get color => switch (this) {
        TaskPriority.low => priorityLowColor,
        TaskPriority.medium => priorityMediumColor,
        TaskPriority.high => priorityHighColor,
      };

  IconData get icon => switch (this) {
        TaskPriority.low => Icons.arrow_downward,
        TaskPriority.medium => Icons.remove,
        TaskPriority.high => Icons.arrow_upward,
      };
}
