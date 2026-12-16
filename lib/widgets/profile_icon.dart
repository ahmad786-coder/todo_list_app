import 'package:flutter/material.dart';

/// Circular profile avatar (uses `assets/people.png`).
class ProfileIcon extends StatelessWidget {
  const ProfileIcon({
    super.key,
    required this.size,
    this.hero = false,
    this.heroTag = 'profileImage',
    this.onTap,
  });

  final double size;
  final bool hero;
  final String heroTag;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final clampedSize = size.clamp(28.0, 200.0);

    Widget avatar = Container(
      width: clampedSize,
      height: clampedSize,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
        image: DecorationImage(
          image: AssetImage('assets/people.png'),
          fit: BoxFit.cover,
        ),
      ),
    );

    if (hero) {
      avatar = Hero(tag: heroTag, child: avatar);
    }
    if (onTap != null) {
      avatar = GestureDetector(onTap: onTap, child: avatar);
    }
    return avatar;
  }
}
