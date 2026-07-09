import 'package:task_master/home_page.dart';
import 'package:task_master/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme(bool isDark) {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(statusBarColor: Colors.transparent),
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "To-Do App",
      themeMode: _themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: tDBG,
        appBarTheme: const AppBarTheme(backgroundColor: tDBG),
        drawerTheme: const DrawerThemeData(backgroundColor: tDBG),
        cardColor: Colors.white,
        colorScheme: ColorScheme.light(
          primary: tdgreen,
          secondary: tDBlue,
          surface: tDBG,
          onSurface: tDBlack,
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: tDDarkBG,
        appBarTheme: const AppBarTheme(backgroundColor: tDDarkBG),
        drawerTheme: const DrawerThemeData(backgroundColor: tDDarkBG),
        cardColor: tDDarkCard,
        colorScheme: ColorScheme.dark(
          primary: tdgreen,
          secondary: tDBlue,
          surface: tDDarkBG,
          onSurface: Colors.white,
        ),
      ),
      home: HomePage(
        onThemeToggle: _toggleTheme,
        isDarkMode: _themeMode == ThemeMode.dark,
      ),
    );
  }
}
