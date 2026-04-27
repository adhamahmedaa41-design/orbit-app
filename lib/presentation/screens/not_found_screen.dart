import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/app_colors.dart';
import '../widgets/gradient_button.dart';
import '../widgets/gradient_text.dart';
import '../widgets/orbit_logo.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const OrbitLogo(fontSize: 36),
                const SizedBox(height: 24),
                Icon(Icons.error_outline, color: AppColors.crimson, size: 48),
                const SizedBox(height: 16),
                GradientText(
                  text: '404',
                  style: TextStyle(fontSize: 80, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text('Page Not Found',
                    style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 24),
                GradientButton(
                  text: 'Return to Home',
                  width: 200,
                  onPressed: () => context.go('/'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
