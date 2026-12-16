import 'package:task_master/models/todo.dart';

/// Completion-status filter shown as chips on the home screen.
enum StatusFilter { all, active, completed }

extension StatusFilterLabel on StatusFilter {
  String get label => switch (this) {
        StatusFilter.all => 'All',
        StatusFilter.active => 'Active',
        StatusFilter.completed => 'Completed',
      };
}

/// Ways the task list can be ordered.
enum SortOption { newest, oldest, dueDate, priority, title }

extension SortOptionLabel on SortOption {
  String get label => switch (this) {
        SortOption.newest => 'Newest first',
        SortOption.oldest => 'Oldest first',
        SortOption.dueDate => 'Due date',
        SortOption.priority => 'Priority',
        SortOption.title => 'Title (A–Z)',
      };
}

/// Applies search text, status/category filters and sorting.
///
/// Pure function (no Flutter, no I/O) so it is fully unit-testable.
/// Search matches title and notes, case-insensitively.
List<Todo> applyTaskQuery({
  required List<Todo> tasks,
  String search = '',
  StatusFilter status = StatusFilter.all,
  TaskCategory? category,
  SortOption sort = SortOption.newest,
}) {
  final query = search.trim().toLowerCase();

  final filtered = tasks.where((task) {
    if (status == StatusFilter.active && task.isDone) return false;
    if (status == StatusFilter.completed && !task.isDone) return false;
    if (category != null && task.category != category) return false;
    if (query.isNotEmpty &&
        !task.title.toLowerCase().contains(query) &&
        !task.notes.toLowerCase().contains(query)) {
      return false;
    }
    return true;
  }).toList();

  int byTitleThenId(Todo a, Todo b) {
    final byTitle = a.title.toLowerCase().compareTo(b.title.toLowerCase());
    return byTitle != 0 ? byTitle : a.id.compareTo(b.id);
  }

  filtered.sort((a, b) {
    final result = switch (sort) {
      SortOption.newest => b.createdAt.compareTo(a.createdAt),
      SortOption.oldest => a.createdAt.compareTo(b.createdAt),
      SortOption.title => byTitleThenId(a, b),
      SortOption.priority => b.priority.index.compareTo(a.priority.index),
      SortOption.dueDate => _compareDueDates(a, b),
    };
    // Deterministic tie-break so equal items never shuffle between builds.
    return result != 0 ? result : byTitleThenId(a, b);
  });

  return filtered;
}

/// Earliest due date first; tasks without a due date go last.
int _compareDueDates(Todo a, Todo b) {
  final dueA = a.dueDate;
  final dueB = b.dueDate;
  if (dueA == null && dueB == null) return 0;
  if (dueA == null) return 1;
  if (dueB == null) return -1;
  return dueA.compareTo(dueB);
}

/// Aggregate counts for the stats header.
class TaskStats {
  const TaskStats({
    required this.total,
    required this.done,
    required this.remaining,
    required this.overdue,
  });

  final int total;
  final int done;
  final int remaining;
  final int overdue;

  /// 0.0–1.0; 0 when there are no tasks.
  double get completionRate => total == 0 ? 0 : done / total;
}

TaskStats computeStats(List<Todo> tasks, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  var done = 0;
  var overdue = 0;
  for (final task in tasks) {
    if (task.isDone) done++;
    if (task.isOverdueAt(reference)) overdue++;
  }
  return TaskStats(
    total: tasks.length,
    done: done,
    remaining: tasks.length - done,
    overdue: overdue,
  );
}
