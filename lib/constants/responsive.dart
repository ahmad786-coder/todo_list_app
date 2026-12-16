import 'package:flutter/material.dart';

/// Width as a percentage of the screen (capped on large screens).
double wp(double percent, BuildContext context) {
  final width = MediaQuery.of(context).size.width;
  final refWidth = width > 768 ? 768.0 : width;
  return refWidth * percent / 100;
}

/// Height as a percentage of the screen (capped on large screens).
double hp(double percent, BuildContext context) {
  final height = MediaQuery.of(context).size.height;
  final refHeight = height > 642 ? 642.0 : height;
  return refHeight * percent / 100;
}

/// Font size scaled by the user's text-size setting, within sane bounds.
double sp(double size, BuildContext context) {
  final scale = MediaQuery.textScalerOf(context).scale(1.0);
  return size * scale.clamp(0.8, 1.3);
}
