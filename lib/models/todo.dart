/// Priority of a task. Declaration order is low -> high so that
/// [TaskPriority.index] can be used for sorting.
enum TaskPriority { low, medium, high }

extension TaskPriorityLabel on TaskPriority {
  String get label => switch (this) {
        TaskPriority.low => 'Low',
        TaskPriority.medium => 'Medium',
        TaskPriority.high => 'High',
      };
}

/// Category a task belongs to.
enum TaskCategory { personal, work, shopping, health, study, other }

extension TaskCategoryLabel on TaskCategory {
  String get label => switch (this) {
        TaskCategory.personal => 'Personal',
        TaskCategory.work => 'Work',
        TaskCategory.shopping => 'Shopping',
        TaskCategory.health => 'Health',
        TaskCategory.study => 'Study',
        TaskCategory.other => 'Other',
      };
}

/// A single to-do item.
///
/// Immutable: use [copyWith] to produce an updated copy. Serialises to and
/// from JSON for local persistence (see `TodoStorage`).
class Todo {
  const Todo({
    required this.id,
    required this.title,
    this.notes = '',
    this.isDone = false,
    this.category = TaskCategory.personal,
    this.priority = TaskPriority.medium,
    this.dueDate,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String notes;
  final bool isDone;
  final TaskCategory category;
  final TaskPriority priority;

  /// Optional due date (date part is what matters; time is ignored in UI).
  final DateTime? dueDate;
  final DateTime createdAt;

  /// True when the task is unfinished and its due date is before today.
  bool isOverdueAt(DateTime now) {
    final due = dueDate;
    if (due == null || isDone) return false;
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(due.year, due.month, due.day);
    return dueDay.isBefore(today);
  }

  bool get isOverdue => isOverdueAt(DateTime.now());

  Todo copyWith({
    String? title,
    String? notes,
    bool? isDone,
    TaskCategory? category,
    TaskPriority? priority,
    DateTime? dueDate,
    bool clearDueDate = false,
  }) {
    return Todo(
      id: id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      isDone: isDone ?? this.isDone,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'notes': notes,
        'isDone': isDone,
        'category': category.name,
        'priority': priority.name,
        'dueDate': dueDate?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  /// Tolerant parser: unknown/missing values fall back to safe defaults so
  /// older or partially corrupted stored data never crashes the app.
  factory Todo.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(Object? value) =>
        value is String ? DateTime.tryParse(value) : null;

    return Todo(
      id: (json['id'] as String?) ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      // Backwards compatibility with the original tutorial model, which
      // stored the text under `todoText`.
      title: (json['title'] as String?) ??
          (json['todoText'] as String?) ??
          'Untitled task',
      notes: (json['notes'] as String?) ?? '',
      isDone: (json['isDone'] as bool?) ?? false,
      category: TaskCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => TaskCategory.personal,
      ),
      priority: TaskPriority.values.firstWhere(
        (p) => p.name == json['priority'],
        orElse: () => TaskPriority.medium,
      ),
      dueDate: parseDate(json['dueDate']),
      createdAt: parseDate(json['createdAt']) ?? DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Todo &&
          other.id == id &&
          other.title == title &&
          other.notes == notes &&
          other.isDone == isDone &&
          other.category == category &&
          other.priority == priority &&
          other.dueDate == dueDate &&
          other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(
        id,
        title,
        notes,
        isDone,
        category,
        priority,
        dueDate,
        createdAt,
      );

  @override
  String toString() => 'Todo(id: $id, title: $title, isDone: $isDone, '
      'category: ${category.name}, priority: ${priority.name}, '
      'dueDate: $dueDate)';

  /// Sample tasks shown only on the very first launch (before anything has
  /// ever been saved). Deleting them all does not bring them back.
  static List<Todo> seedTasks(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return <Todo>[
      Todo(
        id: 'seed-1',
        title: 'Welcome to Task Master',
        notes: 'Tap a task to edit it, swipe left to delete (with undo).',
        category: TaskCategory.personal,
        priority: TaskPriority.high,
        dueDate: today,
        // Newest first is the default sort, so seed-1 gets the latest
        // timestamp to appear at the top.
        createdAt: now.add(const Duration(seconds: 2)),
      ),
      Todo(
        id: 'seed-2',
        title: 'Plan your day',
        notes: 'Use categories, priorities and due dates to stay organised.',
        category: TaskCategory.work,
        priority: TaskPriority.medium,
        dueDate: today.add(const Duration(days: 1)),
        createdAt: now.add(const Duration(seconds: 1)),
      ),
      Todo(
        id: 'seed-3',
        title: 'Try dark mode',
        notes: 'Open the drawer and flip the theme switch — it is remembered.',
        category: TaskCategory.other,
        priority: TaskPriority.low,
        createdAt: now,
      ),
    ];
  }
}
