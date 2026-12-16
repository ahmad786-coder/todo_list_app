import 'package:flutter/material.dart';
import 'package:task_master/constants/category_ui.dart';
import 'package:task_master/constants/colors.dart';
import 'package:task_master/constants/responsive.dart';
import 'package:task_master/logic/task_query.dart';
import 'package:task_master/models/todo.dart';
import 'package:task_master/profile_page.dart';
import 'package:task_master/services/todo_storage.dart';
import 'package:task_master/widgets/empty_state.dart';
import 'package:task_master/widgets/profile_icon.dart';
import 'package:task_master/widgets/stats_header.dart';
import 'package:task_master/widgets/task_form.dart';
import 'package:task_master/widgets/task_tile.dart';

/// Main screen: stats header, search, status/category filters, sorting,
/// and the task list (add / edit / toggle / swipe-to-delete with undo).
/// Every change is persisted immediately via [TodoStorage].
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.onThemeToggle,
    required this.isDarkMode,
    this.storage = const TodoStorage(),
  });

  final ValueChanged<bool> onThemeToggle;
  final bool isDarkMode;
  final TodoStorage storage;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Todo> _tasks = <Todo>[];
  bool _loading = true;

  final TextEditingController _searchController = TextEditingController();
  String _search = '';
  StatusFilter _statusFilter = StatusFilter.all;
  TaskCategory? _categoryFilter;
  SortOption _sort = SortOption.newest;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    final stored = await widget.storage.loadTasks();
    if (!mounted) return;
    setState(() {
      // null = first launch ever -> seed sample tasks and persist them.
      _tasks = stored ?? Todo.seedTasks(DateTime.now());
      _loading = false;
    });
    if (stored == null) {
      await widget.storage.saveTasks(_tasks);
    }
  }

  Future<void> _persist() => widget.storage.saveTasks(_tasks);

  List<Todo> get _visibleTasks => applyTaskQuery(
        tasks: _tasks,
        search: _search,
        status: _statusFilter,
        category: _categoryFilter,
        sort: _sort,
      );

  bool get _hasActiveFilters =>
      _search.trim().isNotEmpty ||
      _statusFilter != StatusFilter.all ||
      _categoryFilter != null;

  void _clearFilters() {
    setState(() {
      _search = '';
      _searchController.clear();
      _statusFilter = StatusFilter.all;
      _categoryFilter = null;
    });
  }

  Future<void> _addTask() async {
    final created = await TaskForm.show(context);
    if (created == null || !mounted) return;
    setState(() => _tasks = <Todo>[created, ..._tasks]);
    await _persist();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added "${created.title}"')),
    );
  }

  Future<void> _editTask(Todo task) async {
    final updated = await TaskForm.show(context, existing: task);
    if (updated == null || !mounted) return;
    setState(() {
      _tasks = _tasks.map((t) => t.id == updated.id ? updated : t).toList();
    });
    await _persist();
  }

  Future<void> _toggleTask(Todo task, bool isDone) async {
    setState(() {
      _tasks = _tasks
          .map((t) => t.id == task.id ? t.copyWith(isDone: isDone) : t)
          .toList();
    });
    await _persist();
  }

  /// Swipe-to-delete with an Undo action that restores the task at its
  /// original position.
  Future<void> _deleteTask(Todo task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index < 0) return;
    setState(() => _tasks = List<Todo>.of(_tasks)..removeAt(index));
    await _persist();
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Deleted "${task.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            setState(() {
              final restored = List<Todo>.of(_tasks);
              restored.insert(
                index.clamp(0, restored.length),
                task,
              );
              _tasks = restored;
            });
            await _persist();
          },
        ),
      ),
    );
  }

  Future<void> _clearCompleted() async {
    final completed = _tasks.where((t) => t.isDone).length;
    if (completed == 0) return;
    setState(() => _tasks = _tasks.where((t) => !t.isDone).toList());
    await _persist();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Cleared $completed completed task(s)')),
    );
  }

  void _navigateToProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ProfilePage(
          stats: computeStats(_tasks),
          isDarkMode: widget.isDarkMode,
          onThemeToggle: widget.onThemeToggle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stats = computeStats(_tasks);
    final visible = _visibleTasks;

    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            tooltip: 'Menu',
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: const Text(
          'Task Master',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: widget.isDarkMode ? 'Light mode' : 'Dark mode',
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: () => widget.onThemeToggle(!widget.isDarkMode),
          ),
          PopupMenuButton<String>(
            tooltip: 'More options',
            onSelected: (value) {
              if (value == 'clearCompleted') _clearCompleted();
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'clearCompleted',
                enabled: stats.done > 0,
                child: const Row(
                  children: [
                    Icon(Icons.cleaning_services_outlined, size: 18),
                    SizedBox(width: 8),
                    Text('Clear completed'),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ProfileIcon(
              size: 36,
              hero: true,
              onTap: _navigateToProfile,
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTask,
        icon: const Icon(Icons.add),
        label: const Text('New task'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: wp(4, context)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    StatsHeader(stats: stats),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _searchController,
                      onChanged: (value) =>
                          setState(() => _search = value),
                      decoration: InputDecoration(
                        hintText: 'Search tasks…',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _search.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _search = '');
                                },
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildFilterBar(),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          "All To-Do's",
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${visible.length})',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        PopupMenuButton<SortOption>(
                          tooltip: 'Sort tasks',
                          initialValue: _sort,
                          onSelected: (option) =>
                              setState(() => _sort = option),
                          itemBuilder: (context) => [
                            for (final option in SortOption.values)
                              PopupMenuItem<SortOption>(
                                value: option,
                                child: Row(
                                  children: [
                                    Icon(
                                      option == _sort
                                          ? Icons.check
                                          : Icons.sort,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(option.label),
                                  ],
                                ),
                              ),
                          ],
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.sort, size: 18),
                              const SizedBox(width: 4),
                              Text(_sort.label),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Expanded(child: _buildTaskList(visible)),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildFilterBar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final status in StatusFilter.values)
              ChoiceChip(
                label: Text(status.label),
                selected: _statusFilter == status,
                onSelected: (_) => setState(() => _statusFilter = status),
              ),
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('All categories'),
                selected: _categoryFilter == null,
                onSelected: (_) =>
                    setState(() => _categoryFilter = null),
              ),
              const SizedBox(width: 8),
              for (final category in TaskCategory.values) ...[
                ChoiceChip(
                  avatar: Icon(category.icon, size: 16),
                  label: Text(category.label),
                  selected: _categoryFilter == category,
                  onSelected: (selected) => setState(
                    () => _categoryFilter = selected ? category : null,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTaskList(List<Todo> visible) {
    if (_tasks.isEmpty) {
      return EmptyState(
        icon: Icons.task_alt,
        title: 'No tasks yet',
        message: 'Your list is empty. Add your first task and '
            'start getting things done.',
        actionLabel: 'Add your first task',
        onAction: _addTask,
      );
    }
    if (visible.isEmpty) {
      return EmptyState(
        icon: Icons.search_off,
        title: 'Nothing matches',
        message: _hasActiveFilters
            ? 'No tasks match your search and filters. '
                'Try a different search or clear the filters.'
            : 'No tasks to show here.',
        actionLabel: _hasActiveFilters ? 'Clear filters' : null,
        onAction: _hasActiveFilters ? _clearFilters : null,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: visible.length,
      itemBuilder: (context, index) {
        final task = visible[index];
        return Dismissible(
          key: ValueKey<String>(task.id),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => _deleteTask(task),
          background: Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: overdueColor,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.delete_outline, color: Colors.white),
                SizedBox(width: 6),
                Text(
                  'Delete',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          child: TaskTile(
            task: task,
            onToggle: (isDone) => _toggleTask(task, isDone),
            onEdit: () => _editTask(task),
          ),
        );
      },
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    final theme = Theme.of(context);
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: theme.scaffoldBackgroundColor),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ProfileIcon(size: 56),
                const SizedBox(height: 10),
                Text(
                  'Task Master',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Stay organised, get things done.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Home'),
            onTap: () => Navigator.of(context).pop(),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profile'),
            onTap: () {
              Navigator.of(context).pop();
              _navigateToProfile();
            },
          ),
          SwitchListTile(
            secondary: Icon(
              widget.isDarkMode
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
            ),
            title: Text(widget.isDarkMode ? 'Dark mode' : 'Light mode'),
            value: widget.isDarkMode,
            onChanged: widget.onThemeToggle,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () {
              Navigator.of(context).pop();
              showAboutDialog(
                context: context,
                applicationName: 'Task Master',
                applicationVersion: '1.1.0',
                applicationLegalese:
                    'A professional to-do app built with Flutter. '
                    'Tasks are stored locally on your device.',
              );
            },
          ),
        ],
      ),
    );
  }
}
