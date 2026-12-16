import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_master/logic/task_query.dart';
import 'package:task_master/models/todo.dart';
import 'package:task_master/services/todo_storage.dart';

Todo makeTask({
  String id = '1',
  String title = 'Task',
  String notes = '',
  bool isDone = false,
  TaskCategory category = TaskCategory.personal,
  TaskPriority priority = TaskPriority.medium,
  DateTime? dueDate,
  DateTime? createdAt,
}) {
  return Todo(
    id: id,
    title: title,
    notes: notes,
    isDone: isDone,
    category: category,
    priority: priority,
    dueDate: dueDate,
    createdAt: createdAt ?? DateTime(2026, 1, 1),
  );
}

void main() {
  group('Todo model', () {
    test('JSON round-trip preserves every field', () {
      final task = makeTask(
        id: 'abc',
        title: 'Buy milk',
        notes: 'Oat milk',
        isDone: true,
        category: TaskCategory.shopping,
        priority: TaskPriority.high,
        dueDate: DateTime(2026, 12, 20),
        createdAt: DateTime(2026, 12, 16, 10, 30),
      );
      expect(Todo.fromJson(task.toJson()), equals(task));
    });

    test('fromJson falls back safely on missing/unknown values', () {
      final task = Todo.fromJson(<String, dynamic>{
        'id': 'x',
        'title': 'Legacy',
        'category': 'not-a-category',
        'priority': 'urgent!!!',
      });
      expect(task.title, 'Legacy');
      expect(task.category, TaskCategory.personal);
      expect(task.priority, TaskPriority.medium);
      expect(task.isDone, isFalse);
      expect(task.dueDate, isNull);
    });

    test('fromJson understands the old tutorial todoText field', () {
      final task = Todo.fromJson(<String, dynamic>{
        'id': '01',
        'todoText': 'Water Drink',
        'isDone': true,
      });
      expect(task.title, 'Water Drink');
      expect(task.isDone, isTrue);
    });

    test('copyWith updates fields and can clear the due date', () {
      final task = makeTask(dueDate: DateTime(2026, 12, 20));
      final renamed = task.copyWith(title: 'New name', isDone: true);
      expect(renamed.title, 'New name');
      expect(renamed.isDone, isTrue);
      expect(renamed.dueDate, DateTime(2026, 12, 20));

      final cleared = task.copyWith(clearDueDate: true);
      expect(cleared.dueDate, isNull);
    });

    test('isOverdueAt: past due + unfinished only', () {
      final now = DateTime(2026, 12, 16, 15);
      expect(
        makeTask(dueDate: DateTime(2026, 12, 15)).isOverdueAt(now),
        isTrue,
      );
      // Due today is not overdue, even late in the day.
      expect(
        makeTask(dueDate: DateTime(2026, 12, 16)).isOverdueAt(now),
        isFalse,
      );
      // Completed tasks are never overdue.
      expect(
        makeTask(dueDate: DateTime(2026, 12, 1), isDone: true)
            .isOverdueAt(now),
        isFalse,
      );
      expect(makeTask().isOverdueAt(now), isFalse);
    });
  });

  group('TodoStorage encode/decode', () {
    test('encode then decode returns the same tasks', () {
      final tasks = <Todo>[
        makeTask(id: '1', title: 'One'),
        makeTask(
          id: '2',
          title: 'Two',
          isDone: true,
          category: TaskCategory.work,
          priority: TaskPriority.low,
        ),
      ];
      expect(TodoStorage.decodeTasks(TodoStorage.encodeTasks(tasks)), tasks);
    });

    test('corrupt data decodes to an empty list, never throws', () {
      expect(TodoStorage.decodeTasks('not json at all'), isEmpty);
      expect(TodoStorage.decodeTasks('{"not":"a list"}'), isEmpty);
      expect(TodoStorage.decodeTasks('[]'), isEmpty);
    });

    test('malformed entries are skipped, valid ones kept', () {
      final decoded = TodoStorage.decodeTasks(
        '[{"id":"1","title":"Kept"}, 42, "nope", {"id":"2","title":"Also kept"}]',
      );
      expect(decoded.map((t) => t.title), <String>['Kept', 'Also kept']);
    });
  });

  group('TodoStorage with SharedPreferences', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    test('first launch: loadTasks returns null (seed signal)', () async {
      expect(await const TodoStorage().loadTasks(), isNull);
    });

    test('saved tasks load back; empty list stays empty (no reseed)',
        () async {
      const storage = TodoStorage();
      await storage.saveTasks(<Todo>[makeTask(title: 'Persisted')]);
      final loaded = await storage.loadTasks();
      expect(loaded, hasLength(1));
      expect(loaded!.single.title, 'Persisted');

      await storage.saveTasks(<Todo>[]);
      expect(await storage.loadTasks(), isEmpty);
    });

    test('theme preference round-trips', () async {
      const storage = TodoStorage();
      expect(await storage.loadDarkMode(), isNull);
      await storage.saveDarkMode(true);
      expect(await storage.loadDarkMode(), isTrue);
      await storage.saveDarkMode(false);
      expect(await storage.loadDarkMode(), isFalse);
    });
  });

  group('applyTaskQuery', () {
    final tasks = <Todo>[
      makeTask(
        id: '1',
        title: 'Buy milk',
        category: TaskCategory.shopping,
        priority: TaskPriority.low,
        createdAt: DateTime(2026, 1, 1),
      ),
      makeTask(
        id: '2',
        title: 'Finish report',
        notes: 'Quarterly numbers',
        category: TaskCategory.work,
        priority: TaskPriority.high,
        dueDate: DateTime(2026, 1, 10),
        createdAt: DateTime(2026, 1, 3),
      ),
      makeTask(
        id: '3',
        title: 'Morning run',
        isDone: true,
        category: TaskCategory.health,
        priority: TaskPriority.medium,
        dueDate: DateTime(2026, 1, 5),
        createdAt: DateTime(2026, 1, 2),
      ),
    ];

    test('search matches title and notes, case-insensitively', () {
      expect(
        applyTaskQuery(tasks: tasks, search: 'MILK').single.id,
        '1',
      );
      expect(
        applyTaskQuery(tasks: tasks, search: 'quarterly').single.id,
        '2',
      );
      expect(applyTaskQuery(tasks: tasks, search: 'zzz'), isEmpty);
    });

    test('status filter splits active and completed', () {
      expect(
        applyTaskQuery(tasks: tasks, status: StatusFilter.active)
            .map((t) => t.id),
        containsAll(<String>['1', '2']),
      );
      expect(
        applyTaskQuery(tasks: tasks, status: StatusFilter.completed)
            .single
            .id,
        '3',
      );
    });

    test('category filter and combined filters', () {
      expect(
        applyTaskQuery(tasks: tasks, category: TaskCategory.work)
            .single
            .id,
        '2',
      );
      expect(
        applyTaskQuery(
          tasks: tasks,
          category: TaskCategory.health,
          status: StatusFilter.active,
        ),
        isEmpty,
      );
    });

    test('sorts: newest, priority, due date (no-date last), title', () {
      expect(
        applyTaskQuery(tasks: tasks).map((t) => t.id).toList(),
        <String>['2', '3', '1'], // newest first (default)
      );
      expect(
        applyTaskQuery(tasks: tasks, sort: SortOption.priority)
            .map((t) => t.id)
            .toList(),
        <String>['2', '3', '1'], // high, medium, low
      );
      expect(
        applyTaskQuery(tasks: tasks, sort: SortOption.dueDate)
            .map((t) => t.id)
            .toList(),
        <String>['3', '2', '1'], // 5 Jan, 10 Jan, no due date last
      );
      expect(
        applyTaskQuery(tasks: tasks, sort: SortOption.title)
            .map((t) => t.id)
            .toList(),
        <String>['1', '2', '3'],
      );
    });
  });

  group('computeStats', () {
    test('counts total/done/remaining/overdue and completion rate', () {
      final now = DateTime(2026, 12, 16);
      final stats = computeStats(
        <Todo>[
          makeTask(id: '1', isDone: true),
          makeTask(id: '2', dueDate: DateTime(2026, 12, 10)), // overdue
          makeTask(id: '3', dueDate: DateTime(2026, 12, 25)),
          makeTask(id: '4'),
        ],
        now: now,
      );
      expect(stats.total, 4);
      expect(stats.done, 1);
      expect(stats.remaining, 3);
      expect(stats.overdue, 1);
      expect(stats.completionRate, 0.25);
    });

    test('empty list gives zeros, not NaN', () {
      final stats = computeStats(<Todo>[]);
      expect(stats.total, 0);
      expect(stats.completionRate, 0);
    });
  });
}
