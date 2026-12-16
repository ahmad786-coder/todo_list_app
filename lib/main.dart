import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:task_master/home_page.dart';
import 'package:task_master/services/todo_storage.dart';
import 'package:task_master/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );
  runApp(const MyApp());
}

/// Root widget. Owns the light/dark theme choice and persists it so the
/// app reopens in the mode the user last selected.
class MyApp extends StatefulWidget {
  const MyApp({super.key, this.storage = const TodoStorage()});

  final TodoStorage storage;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _restoreTheme();
  }

  Future<void> _restoreTheme() async {
    final isDark = await widget.storage.loadDarkMode();
    if (!mounted || isDark == null) return;
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  Future<void> _toggleTheme(bool isDark) async {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
    await widget.storage.saveDarkMode(isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Task Master',
      themeMode: _themeMode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: HomePage(
        onThemeToggle: _toggleTheme,
        isDarkMode: _themeMode == ThemeMode.dark,
        storage: widget.storage,
      ),
    );
  }
}
