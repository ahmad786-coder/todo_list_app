import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:task_master/constants/category_ui.dart';
import 'package:task_master/constants/colors.dart';
import 'package:task_master/models/todo.dart';

/// One task row: completion checkbox, title/notes, category + priority +
/// due-date chips, and an edit button. Overdue tasks are highlighted.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
  });

  final Todo task;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final overdue = task.isOverdue;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: overdue
            ? const BorderSide(color: overdueColor, width: 1.4)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: task.isDone,
                onChanged: (value) => onToggle(value ?? false),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    Text(
                      task.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        decoration:
                            task.isDone ? TextDecoration.lineThrough : null,
                        color: task.isDone
                            ? theme.colorScheme.onSurfaceVariant
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                    if (task.notes.trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        task.notes,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _MetaChip(
                          icon: task.category.icon,
                          label: task.category.label,
                          color: task.category.color,
                        ),
                        _MetaChip(
                          icon: task.priority.icon,
                          label: '${task.priority.label} priority',
                          color: task.priority.color,
                        ),
                        if (task.dueDate != null)
                          _MetaChip(
                            icon: overdue
                                ? Icons.warning_amber_rounded
                                : Icons.calendar_today_outlined,
                            label: _dueLabel(task.dueDate!, overdue),
                            color: overdue
                                ? overdueColor
                                : theme.colorScheme.primary,
                            emphasised: overdue,
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit task',
                icon: const Icon(Icons.edit_outlined),
                onPressed: onEdit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// "Today", "Tomorrow", "Overdue · 12 Dec" or "Fri, 20 Dec".
  static String _dueLabel(DateTime due, bool overdue) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(due.year, due.month, due.day);
    final diff = dueDay.difference(today).inDays;
    final formatted = DateFormat('EEE, d MMM').format(due);
    if (overdue) return 'Overdue · $formatted';
    if (diff == 0) return 'Due today';
    if (diff == 1) return 'Due tomorrow';
    return 'Due $formatted';
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    required this.color,
    this.emphasised = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: emphasised ? 0.20 : 0.14),
        borderRadius: BorderRadius.circular(20),
        border: emphasised ? Border.all(color: color) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: emphasised ? FontWeight.w700 : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
