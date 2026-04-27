import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';

class BottomNavBarWidget extends ConsumerWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBarWidget({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGuest = ref.watch(authProvider).isGuest;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = (isDark ? AppColors.darkSurface : AppColors.lightSurface).withOpacity(0.7);
    final l = AppLocalizations.of(context);

    if (isGuest) {
      // Single-item nav for guests — BottomNavigationBar requires >= 2 items
      return ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            color: bgColor,
            child: SafeArea(
              child: SizedBox(
                height: 56,
                child: InkWell(
                  onTap: () => onTap(0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.favorite, color: AppColors.crimson, size: 24),
                      const SizedBox(height: 4),
                      Text(
                        l?.navMedicalProfile ?? 'Medical',
                        style: TextStyle(color: AppColors.crimson, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final items = [
      BottomNavigationBarItem(icon: const Icon(Icons.show_chart), label: l?.navDashboard ?? 'Dashboard'),
      BottomNavigationBarItem(icon: const Icon(Icons.favorite), label: l?.navMedicalProfile ?? 'Medical'),
      BottomNavigationBarItem(icon: const Icon(Icons.phone), label: l?.navContacts ?? 'Contacts'),
      BottomNavigationBarItem(icon: const Icon(Icons.description), label: l?.navIncidents ?? 'Incidents'),
      BottomNavigationBarItem(icon: const Icon(Icons.settings), label: l?.navSettings ?? 'Settings'),
    ];

    final clampedIndex = currentIndex.clamp(0, items.length - 1);

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: BottomNavigationBar(
          currentIndex: clampedIndex,
          onTap: onTap,
          type: BottomNavigationBarType.fixed,
          backgroundColor: bgColor,
          selectedItemColor: AppColors.crimson,
          unselectedItemColor: isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          items: items,
        ),
      ),
    );
  }
}
