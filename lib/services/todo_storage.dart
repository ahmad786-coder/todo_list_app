import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_master/models/todo.dart';

/// Local persistence for tasks and the theme preference.
///
/// Tasks are stored as a single JSON string in [SharedPreferences].
/// [loadTasks] returns `null` when nothing has ever been saved, which lets
/// the UI distinguish a first launch (show seed tasks) from a user who
/// deliberately deleted every task (show the empty state).
class TodoStorage {
  const TodoStorage();

  static const String tasksKey = 'tasks_v1';
  static const String darkModeKey = 'dark_mode';

  Future<List<Todo>?> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(tasksKey)) return null;
    final raw = prefs.getString(tasksKey);
    if (raw == null) return null;
    return decodeTasks(raw);
  }

  Future<void> saveTasks(List<Todo> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tasksKey, encodeTasks(tasks));
  }

  /// Returns `null` when the user has never chosen a theme.
  Future<bool?> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(darkModeKey)) return null;
    return prefs.getBool(darkModeKey);
  }

  Future<void> saveDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(darkModeKey, isDark);
  }

  // --- Pure encode/decode helpers (unit-testable without a platform) ---

  static String encodeTasks(List<Todo> tasks) =>
      jsonEncode(tasks.map((t) => t.toJson()).toList());

  /// Decodes stored JSON. Corrupt data yields an empty list instead of
  /// throwing, and individual malformed entries are skipped.
  static List<Todo> decodeTasks(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Todo>[];
      final tasks = <Todo>[];
      for (final entry in decoded) {
        if (entry is Map<String, dynamic>) {
          tasks.add(Todo.fromJson(entry));
        } else if (entry is Map) {
          tasks.add(Todo.fromJson(Map<String, dynamic>.from(entry)));
        }
      }
      return tasks;
    } on FormatException {
      return <Todo>[];
    }
  }
}
