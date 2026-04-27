import 'package:flutter/material.dart';

class OrbitLogo extends StatelessWidget {
  final double height;

  const OrbitLogo({super.key, double fontSize = 24}) : height = fontSize;

  const OrbitLogo.sm({super.key}) : height = 20;
  const OrbitLogo.md({super.key}) : height = 24;
  const OrbitLogo.lg({super.key}) : height = 36;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Image.asset(
      'assets/images/orbit_logo.png',
      height: height,
      fit: BoxFit.contain,
      color: isDark ? Colors.white : null,
      colorBlendMode: isDark ? BlendMode.srcIn : null,
    );
  }
}
