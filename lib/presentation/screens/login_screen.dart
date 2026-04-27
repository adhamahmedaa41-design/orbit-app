import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/validators.dart';
import '../../l10n/app_localizations.dart';
import '../../main.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_card.dart';
import '../widgets/orbit_logo.dart';
import '../widgets/gradient_button.dart';
import '../widgets/orbit_input.dart';
import '../widgets/glass_card.dart';
import '../widgets/error_banner.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _userFormKey = GlobalKey<FormState>();
  final _guestFormKey = GlobalKey<FormState>();
  final _doctorFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _braceletController = TextEditingController();
  final _doctorEmailController = TextEditingController();
  final _doctorPasswordController = TextEditingController();

  int _activeTab = 0; // 0 = User Login, 1 = Guest Login, 2 = Doctor Login
  bool _obscurePassword = true;
  bool _obscureDoctorPassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _braceletController.dispose();
    _doctorEmailController.dispose();
    _doctorPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleUserLogin() async {
    if (!_userFormKey.currentState!.validate()) return;
    final notifier = ref.read(authProvider.notifier);
    notifier.clearError();

    try {
      final result = await notifier.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (result != null && result['needsVerification'] == true) {
        final email = result['email'] ?? _emailController.text.trim();
        context.go('/verify-otp?email=${Uri.encodeComponent(email)}');
        return;
      }

      // Reject doctors signing in through the user tab.
      final role = ref.read(authProvider).user?.role;
      if (role == 'doctor') {
        await notifier.logout();
        notifier.setError(ref.read(languageProvider).languageCode == 'ar'
            ? 'هذا حساب طبيب. الرجاء استخدام تبويب تسجيل دخول الطبيب.'
            : 'This is a doctor account. Please use the Doctor login tab.');
        return;
      }

      context.go('/dashboard');
    } catch (_) {
      // Error is set in AuthState by the notifier
    }
  }

  Future<void> _handleDoctorLogin() async {
    if (!_doctorFormKey.currentState!.validate()) return;
    final notifier = ref.read(authProvider.notifier);
    notifier.clearError();

    try {
      final result = await notifier.doctorLogin(
        email: _doctorEmailController.text.trim(),
        password: _doctorPasswordController.text,
      );

      if (!mounted) return;

      if (result != null && result['needsVerification'] == true) {
        final email = result['email'] ?? _doctorEmailController.text.trim();
        context.go('/verify-otp?email=${Uri.encodeComponent(email)}');
        return;
      }

      // Reject non-doctors signing in through the doctor tab.
      final role = ref.read(authProvider).user?.role;
      if (role != 'doctor') {
        await notifier.logout();
        notifier.setError(ref.read(languageProvider).languageCode == 'ar'
            ? 'هذا الحساب ليس حساب طبيب. الرجاء استخدام تبويب تسجيل دخول المستخدم.'
            : 'This is not a doctor account. Please use the User login tab.');
        return;
      }

      context.go('/doctor');
    } catch (_) {}
  }

  Future<void> _handleGuestLogin() async {
    if (!_guestFormKey.currentState!.validate()) return;
    ref.read(authProvider.notifier).clearError();

    try {
      await ref.read(authProvider.notifier).guestLogin(
        braceletCode: _braceletController.text.trim(),
      );

      if (!mounted) return;
      context.go('/medical');
    } catch (_) {
      // Error is set in AuthState by the notifier
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final authState = ref.watch(authProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAr = ref.watch(languageProvider).languageCode == 'ar';
    final textColor = isDark ? AppColors.darkForeground : AppColors.lightForeground;
    final mutedColor = isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        body: Stack(
          children: [
            // Decorative blurred background circles
            Positioned(
              top: -50,
              right: -30,
              child: _buildBlurCircle(110),
            ),
            Positioned(
              bottom: 100,
              left: -40,
              child: _buildBlurCircle(100),
            ),
            Positioned(
              bottom: -30,
              right: 40,
              child: _buildBlurCircle(120),
            ),

            // Main content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      children: [
                        AuthCard(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const OrbitLogo(fontSize: 36),
                              const SizedBox(height: 28),

                              // Tab buttons
                              _buildTabButtons(l, isDark, textColor, mutedColor),
                              const SizedBox(height: 24),

                              // Error banner
                              if (authState.error != null) ...[
                                ErrorBanner(
                                  message: authState.error!,
                                  onDismiss: () =>
                                      ref.read(authProvider.notifier).clearError(),
                                ),
                                const SizedBox(height: 16),
                              ],

                              // Tab content
                              if (_activeTab == 0)
                                _buildUserLoginTab(l, authState, textColor, mutedColor)
                              else if (_activeTab == 1)
                                _buildGuestLoginTab(l, authState, textColor, mutedColor)
                              else
                                _buildDoctorLoginTab(l, authState, textColor, mutedColor),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Emergency portal link
                        InkWell(
                          onTap: () => context.go('/emergency'),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 12),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.shield, color: AppColors.crimson, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  l.authEmergencyPortal,
                                  style: TextStyle(
                                    color: AppColors.crimson,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlurCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.crimson.withOpacity(0.08),
      ),
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
          child: Container(color: Colors.transparent),
        ),
      ),
    );
  }

  Widget _buildTabButtons(AppLocalizations l, bool isDark, Color textColor, Color mutedColor) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkInset : AppColors.lightInset,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(child: _buildTabButton(0, l.authUserLogin, isDark, textColor, mutedColor)),
          Expanded(child: _buildTabButton(1, l.authGuestLogin, isDark, textColor, mutedColor)),
          Expanded(child: _buildTabButton(2, l.authDoctor, isDark, textColor, mutedColor)),
        ],
      ),
    );
  }

  Widget _buildTabButton(
      int index, String label, bool isDark, Color textColor, Color mutedColor) {
    final isActive = _activeTab == index;
    return GestureDetector(
      onTap: () {
        setState(() => _activeTab = index);
        ref.read(authProvider.notifier).clearError();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          gradient: isActive
              ? const LinearGradient(
                  colors: [AppColors.crimson, AppColors.accent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : mutedColor,
              fontSize: 13,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUserLoginTab(AppLocalizations l, AuthState authState, Color textColor, Color mutedColor) {
    return Form(
      key: _userFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OrbitInput(
            controller: _emailController,
            hintText: l.authEmail,
            prefixIcon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.email,
          ),
          const SizedBox(height: 16),
          OrbitInput(
            controller: _passwordController,
            hintText: l.authPassword,
            prefixIcon: Icons.lock_outline,
            obscureText: _obscurePassword,
            validator: Validators.password,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: AppColors.darkForegroundMuted,
                size: 20,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: InkWell(
              onTap: () => context.go('/forgot-password'),
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: Text(
                  l.authForgotPassword,
                  style: TextStyle(
                    color: AppColors.crimson,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          GradientButton(
            text: l.authSignIn,
            isLoading: authState.isLoading,
            loadingText: l.authSigningIn,
            onPressed: _handleUserLogin,
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${l.authNoAccount} ',
                style: TextStyle(color: mutedColor, fontSize: 14),
              ),
              InkWell(
                onTap: () => context.go('/register'),
                borderRadius: BorderRadius.circular(4),
                child: Text(
                  l.authRegister,
                  style: TextStyle(
                    color: AppColors.crimson,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGuestLoginTab(AppLocalizations l, AuthState authState, Color textColor, Color mutedColor) {
    return Form(
      key: _guestFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Info banner
          GlassCard(
            borderColor: AppColors.crimson.withOpacity(0.3),
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: AppColors.crimson, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AppConstants.guestInfo,
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OrbitInput(
            controller: _braceletController,
            hintText: l.authBraceletCode,
            prefixIcon: Icons.shield_outlined,
            textCapitalization: TextCapitalization.characters,
            validator: Validators.braceletCode,
            textStyle: TextStyle(
              fontFamily: 'monospace',
              fontSize: 16,
              color: textColor,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: Text(
              AppConstants.braceletHelper,
              style: TextStyle(color: mutedColor, fontSize: 12),
            ),
          ),
          const SizedBox(height: 20),
          GradientButton(
            text: l.authAccessMedical,
            isLoading: authState.isLoading,
            loadingText: l.authAccessing,
            onPressed: _handleGuestLogin,
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorLoginTab(AppLocalizations l, AuthState authState, Color textColor, Color mutedColor) {
    return Form(
      key: _doctorFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassCard(
            borderColor: AppColors.crimson.withOpacity(0.3),
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.medical_services_outlined, color: AppColors.crimson, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l.authDoctorHint,
                    style: TextStyle(color: mutedColor, fontSize: 13, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OrbitInput(
            controller: _doctorEmailController,
            hintText: l.authDoctorEmail,
            prefixIcon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.email,
          ),
          const SizedBox(height: 16),
          OrbitInput(
            controller: _doctorPasswordController,
            hintText: l.authPassword,
            prefixIcon: Icons.lock_outline,
            obscureText: _obscureDoctorPassword,
            validator: Validators.password,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureDoctorPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.darkForegroundMuted,
                size: 20,
              ),
              onPressed: () =>
                  setState(() => _obscureDoctorPassword = !_obscureDoctorPassword),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: InkWell(
              onTap: () => context.go('/forgot-password'),
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: Text(
                  l.authForgotPassword,
                  style: TextStyle(
                    color: AppColors.crimson,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          GradientButton(
            text: l.authDoctorSignIn,
            isLoading: authState.isLoading,
            loadingText: l.authSigningIn,
            onPressed: _handleDoctorLogin,
          ),
        ],
      ),
    );
  }
}
