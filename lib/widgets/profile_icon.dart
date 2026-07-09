import 'package:flutter/material.dart';

class ProfileIcon extends StatelessWidget {
  final double size;
  final bool hero;
  final String heroTag;
  final VoidCallback? onTap;
  final Animation<double>? pulseAnimation;

  const ProfileIcon({
    super.key,
    required this.size,
    this.hero = false,
    this.heroTag = 'profileImage',
    this.onTap,
    this.pulseAnimation,
  });

  @override
  Widget build(BuildContext context) {
    final clampedSize = size.clamp(28.0, 200.0);

    Widget avatar = Container(
      width: clampedSize,
      height: clampedSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6),
        ],
        image: const DecorationImage(
          image: AssetImage("assets/people.png"),
          fit: BoxFit.cover,
        ),
      ),
    );

    if (pulseAnimation != null) {
      avatar = AnimatedBuilder(
        animation: pulseAnimation!,
        builder: (context, child) =>
            Transform.scale(scale: pulseAnimation!.value, child: child),
        child: avatar,
      );
    }

    if (hero) {
      avatar = Hero(tag: heroTag, child: avatar);
    }

    if (onTap != null) {
      avatar = GestureDetector(onTap: onTap, child: avatar);
    }

    return avatar;
  }
}
