import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../main.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/orbit_logo.dart';

String _initial(String name) =>
    name.isNotEmpty ? name[0].toUpperCase() : 'U';

class TopAppBarWidget extends ConsumerWidget implements PreferredSizeWidget {
  const TopAppBarWidget({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final isDark = ref.watch(themeProvider);
    final locale = ref.watch(languageProvider);
    final isAr = locale.languageCode == 'ar';
    final l = AppLocalizations.of(context);

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: (isDark ? AppColors.darkSurface : AppColors.lightSurface).withOpacity(0.7),
            border: Border(
              bottom: BorderSide(color: AppColors.crimson.withOpacity(0.3), width: 1),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.go(authState.isAuthenticated ? '/dashboard' : '/'),
                    child: const OrbitLogo(fontSize: 20),
                  ),
                  const Spacer(),

                  // Language toggle
                  GestureDetector(
                    onTap: () {
                      ref.read(languageProvider.notifier).setLanguage(isAr ? 'en' : 'ar');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.crimson.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isAr ? 'EN' : 'AR',
                        style: TextStyle(
                          color: AppColors.crimson,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),

                  // Theme toggle
                  IconButton(
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, anim) =>
                          RotationTransition(turns: anim, child: ScaleTransition(scale: anim, child: child)),
                      child: Icon(
                        isDark ? Icons.light_mode : Icons.dark_mode,
                        key: ValueKey(isDark),
                        color: isDark ? AppColors.darkForeground : AppColors.lightForeground,
                        size: 22,
                      ),
                    ),
                    onPressed: () => ref.read(themeProvider.notifier).toggle(),
                  ),
                  // User info & logout
                  if (authState.isAuthenticated) ...[
                    if (authState.isGuest)
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.crimson.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isAr ? 'ضيف' : 'Guest',
                          style: TextStyle(color: AppColors.crimson, fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      )
                    else
                      GestureDetector(
                        onTap: () => context.push('/profile'),
                        child: Container(
                          margin: const EdgeInsets.only(left: 8),
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [AppColors.crimson, AppColors.red800],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              _initial(authState.user?.name ?? authState.user?.username ?? ''),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    IconButton(
                      icon: Icon(Icons.chat_bubble_outline, size: 20,
                          color: isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted),
                      onPressed: () => context.push('/chatbot'),
                    ),
                    IconButton(
                      icon: Icon(Icons.logout, size: 20,
                          color: isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted),
                      tooltip: l?.navLogout ?? 'Logout',
                      onPressed: () {
                        ref.read(authProvider.notifier).logout();
                        context.go('/login');
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
