import 'package:task_master/constants/responsive.dart';
import 'package:task_master/widgets/profile_icon.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: theme.scaffoldBackgroundColor,
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
          child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ProfileIcon(size: wp(30, context), hero: true),
            SizedBox(height: hp(2.5, context)),
            Text(
              "User Profile",
              style: TextStyle(fontSize: sp(26, context), fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
            ),
            SizedBox(height: hp(1.2, context)),
            Text(
              "Welcome to your profile page!",
              style: TextStyle(fontSize: sp(16, context), color: theme.colorScheme.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}
