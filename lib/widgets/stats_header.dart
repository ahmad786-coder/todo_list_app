import 'package:flutter/material.dart';
import 'package:task_master/constants/colors.dart';
import 'package:task_master/logic/task_query.dart';

/// Summary card at the top of the home screen:
/// total / done / remaining counts, overdue warning and a progress bar.
class StatsHeader extends StatelessWidget {
  const StatsHeader({super.key, required this.stats});

  final TaskStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = (stats.completionRate * 100).round();

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _StatValue(
                    label: 'Total',
                    value: stats.total,
                    icon: Icons.list_alt,
                    color: theme.colorScheme.primary,
                  ),
                ),
                Expanded(
                  child: _StatValue(
                    label: 'Done',
                    value: stats.done,
                    icon: Icons.check_circle_outline,
                    color: tdgreen,
                  ),
                ),
                Expanded(
                  child: _StatValue(
                    label: 'Remaining',
                    value: stats.remaining,
                    icon: Icons.pending_actions_outlined,
                    color: tDBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: stats.completionRate,
                minHeight: 8,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  stats.total == 0
                      ? 'No tasks yet'
                      : '$percent% complete',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (stats.overdue > 0)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 15,
                        color: overdueColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${stats.overdue} overdue',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: overdueColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatValue extends StatelessWidget {
  const _StatValue({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          '$value',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
