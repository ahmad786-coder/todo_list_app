import 'package:task_master/constants/colors.dart';
import 'package:task_master/constants/responsive.dart';
import 'package:task_master/models/todo.dart';
import 'package:task_master/profile_page.dart';
import 'package:task_master/widgets/profile_icon.dart';
import 'package:task_master/widgets/to_do_list_item.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomePage extends StatefulWidget {
  final void Function(bool) onThemeToggle;
  final bool isDarkMode;

  const HomePage({
    super.key,
    required this.onThemeToggle,
    required this.isDarkMode,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  final todoList = ToDo.todoList();
  bool _showAddTodo = false;
  List<ToDo> foundTodo = [];

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    foundTodo = todoList;
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);
  }

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _todoController = TextEditingController();

  void _navigateToProfile(BuildContext context) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const ProfilePage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0, 0.3),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _todoHandleChange(ToDo todo) {
    setState(() {
      todo.isDone = !todo.isDone;
    });
  }

  void _todoHandleDelete(String id) {
    setState(() {
      todoList.removeWhere((item) => item.id == id);
      foundTodo = todoList;
    });
  }

  void _addTodoItem(String text) {
    if (text.trim().isEmpty) return;

    setState(() {
      todoList.add(
        ToDo(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          todoText: text,
        ),
      );
      foundTodo = todoList;
      _todoController.clear();
      _showAddTodo = false;
    });
  }

  Widget searchBox() {
    final theme = Theme.of(context);
    return TextField(
      onChanged: (value) {
        _runFilter(value);
      },
      controller: _searchController,
      decoration: InputDecoration(
        focusColor: tDRed,
        hoverColor: Colors.white30,
        filled: true,
        fillColor: theme.cardColor,
        prefixIcon: Icon(Icons.search, color: theme.colorScheme.onSurface),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
        hintText: "Search",
        hintStyle: TextStyle(color: tDGray),
        contentPadding: EdgeInsets.symmetric(
          vertical: hp(1, context),
          horizontal: wp(4, context),
        ),
        isDense: true,
      ),
    );
  }

  void _runFilter(String keyword) {
    List<ToDo> results = [];

    if (keyword.isEmpty) {
      results = todoList;
    } else {
      results = todoList.where((item) {
        return item.todoText!.toLowerCase().contains(keyword.toLowerCase());
      }).toList();
    }

    setState(() {
      foundTodo = results;
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _searchController.dispose();
    _todoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      drawer: _buildDrawer(context),
      body: Container(
        padding: EdgeInsets.symmetric(
          horizontal: wp(4, context),
          vertical: hp(1.2, context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            searchBox(),
            Expanded(
              child: ListView(
                children: [
                  Container(
                    margin: EdgeInsets.only(
                      top: hp(3.5, context),
                      bottom: hp(1.2, context),
                    ),
                    child: Row(
                      children: [
                        Text(
                          "All To-Do's",
                          style: GoogleFonts.mogra(
                            fontSize: sp(32, context),
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _showAddTodo = !_showAddTodo;
                            });
                          },
                          icon: AnimatedScale(
                            scale: _showAddTodo ? 1.5 : 1.0,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            child: AnimatedRotation(
                              turns: _showAddTodo ? 0.125 : 0.0,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              child: Icon(
                                _showAddTodo ? Icons.close : Icons.add,
                                color: tdgreen,
                                size: sp(28, context),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: _showAddTodo
                        ? Padding(
                            padding: EdgeInsets.only(bottom: hp(2.5, context)),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.cardColor,
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 10,
                                        ),
                                      ],
                                    ),
                                    child: TextField(
                                      controller: _todoController,
                                      decoration: const InputDecoration(
                                        hintText: "Add a new To-Do item",
                                        border: InputBorder.none,
                                      ),
                                      onSubmitted: _addTodoItem,
                                    ),
                                  ),
                                ),
                                SizedBox(width: wp(2.5, context)),
                                ElevatedButton(
                                  onPressed: () {
                                    _addTodoItem(_todoController.text);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: tdgreen,
                                    minimumSize: Size(
                                      wp(12, context),
                                      wp(12, context),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.add,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),

                  for (var i = 0; i < foundTodo.length; i++)
                    _buildAnimatedTodoItem(foundTodo[i], i),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedTodoItem(ToDo todo, int index) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(todo.id),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + index * 50),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: ToDoListitem(
        toDo: todo,
        ontodochanged: _todoHandleChange,
        ondeleteitem: _todoHandleDelete,
      ),
    );
  }

  AppBar _buildAppBar() {
    final theme = Theme.of(context);
    return AppBar(
      elevation: 2,
      shadowColor: theme.scaffoldBackgroundColor,
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
      title: Row(
        children: [
          const Spacer(),
          ProfileIcon(
            size: wp(8, context),
            hero: true,
            pulseAnimation: _pulseAnimation,
            onTap: () => _navigateToProfile(context),
          ),
        ],
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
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
                ProfileIcon(size: wp(15, context)),
                const SizedBox(height: 10),
                Text(
                  "To-Do App",
                  style: TextStyle(
                    fontSize: sp(22, context),
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text("Home"),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text("Profile"),
            onTap: () {
              Navigator.pop(context);
              _navigateToProfile(context);
            },
          ),
          SwitchListTile(
            secondary: Icon(
              widget.isDarkMode ? Icons.dark_mode : Icons.light_mode,
            ),
            title: Text(widget.isDarkMode ? "Dark Mode" : "Light Mode"),
            value: widget.isDarkMode,
            onChanged: widget.onThemeToggle,
          ),
        ],
      ),
    );
  }
}
