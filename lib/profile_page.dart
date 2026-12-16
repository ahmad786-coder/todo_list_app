import 'package:flutter/material.dart';
import 'package:task_master/constants/responsive.dart';
import 'package:task_master/logic/task_query.dart';
import 'package:task_master/widgets/profile_icon.dart';
import 'package:task_master/widgets/stats_header.dart';

/// Profile screen: avatar, task summary and theme preference.
/// All parameters are optional so the page also works standalone.
class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    this.stats,
    this.isDarkMode = false,
    this.onThemeToggle,
  });

  final TaskStats? stats;
  final bool isDarkMode;
  final ValueChanged<bool>? onThemeToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: wp(5, context),
            vertical: hp(3, context),
          ),
          child: Column(
            children: [
              ProfileIcon(size: wp(30, context), hero: true),
              SizedBox(height: hp(2.5, context)),
              Text(
                'User Profile',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Welcome to your profile page!',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (stats != null) ...[
                const SizedBox(height: 24),
                StatsHeader(stats: stats!),
              ],
              if (onThemeToggle != null) ...[
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  child: SwitchListTile(
                    secondary: Icon(
                      isDarkMode
                          ? Icons.dark_mode_outlined
                          : Icons.light_mode_outlined,
                    ),
                    title: Text(isDarkMode ? 'Dark mode' : 'Light mode'),
                    subtitle: const Text('Your choice is remembered'),
                    value: isDarkMode,
                    onChanged: onThemeToggle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
