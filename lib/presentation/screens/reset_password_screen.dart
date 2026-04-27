import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_colors.dart';
import '../../core/utils/validators.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_card.dart';
import '../widgets/gradient_button.dart';
import '../widgets/orbit_input.dart';
import '../widgets/error_banner.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  final String token;

  const ResetPasswordScreen({super.key, required this.token});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  bool _isSuccess = false;
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String get _strengthLabel {
    final password = _passwordController.text;
    if (password.isEmpty) return '';
    return password.length >= 8 ? 'Strong' : 'Weak';
  }

  Color get _strengthColor {
    final password = _passwordController.text;
    if (password.isEmpty) return Colors.transparent;
    return password.length >= 8 ? AppColors.green : AppColors.destructive;
  }

  Future<void> _handleResetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await ref.read(authRepoProvider).resetPassword(
        token: widget.token,
        password: _passwordController.text,
      );

      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isSuccess = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Failed to reset password. The link may have expired.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Stack(
        children: [
          // Decorative blurred background circles
          Positioned(
            top: -40,
            left: -30,
            child: _buildBlurCircle(120),
          ),
          Positioned(
            bottom: 100,
            right: -40,
            child: _buildBlurCircle(100),
          ),
          Positioned(
            bottom: -30,
            left: 80,
            child: _buildBlurCircle(110),
          ),

          // Main content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: _isSuccess
                      ? _buildSuccessState(isDark)
                      : _buildFormState(isDark),
                ),
              ),
            ),
          ),
        ],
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

  Widget _buildFormState(bool isDark) {
    final textColor =
        isDark ? AppColors.darkForeground : AppColors.lightForeground;
    final mutedColor =
        isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted;

    return AuthCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Center(
              child: Text(
                'Reset Password',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Enter your new password below.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: mutedColor, height: 1.5),
              ),
            ),
            const SizedBox(height: 28),

            // Error banner
            if (_error != null) ...[
              ErrorBanner(
                message: _error!,
                onDismiss: () => setState(() => _error = null),
              ),
              const SizedBox(height: 16),
            ],

            // New password
            OrbitInput(
              controller: _passwordController,
              hintText: 'New Password',
              prefixIcon: Icons.lock_outline,
              obscureText: _obscurePassword,
              validator: Validators.password,
              onChanged: (_) => setState(() {}),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.darkForegroundMuted,
                  size: 20,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            const SizedBox(height: 10),

            // Password strength indicator
            if (_passwordController.text.isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _strengthColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _strengthColor.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _strengthLabel == 'Strong'
                          ? Icons.check_circle_outline
                          : Icons.info_outline,
                      color: _strengthColor,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _strengthLabel,
                      style: TextStyle(
                        color: _strengthColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),

            // Confirm password
            OrbitInput(
              controller: _confirmPasswordController,
              hintText: 'Confirm New Password',
              prefixIcon: Icons.lock_outline,
              obscureText: _obscureConfirmPassword,
              validator: (value) =>
                  Validators.confirmPassword(value, _passwordController.text),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.darkForegroundMuted,
                  size: 20,
                ),
                onPressed: () => setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword),
              ),
            ),
            const SizedBox(height: 24),

            // Submit button
            GradientButton(
              text: 'Reset Password',
              isLoading: _isLoading,
              loadingText: 'Resetting...',
              onPressed: _handleResetPassword,
            ),
            const SizedBox(height: 20),

            // Back to login
            Center(
              child: InkWell(
                onTap: () => context.go('/login'),
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_back,
                          color: mutedColor, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        'Back to Login',
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessState(bool isDark) {
    final textColor =
        isDark ? AppColors.darkForeground : AppColors.lightForeground;
    final mutedColor =
        isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted;

    return AuthCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Check icon in gradient circle
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.crimson, AppColors.accent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child:
                  const Icon(Icons.check_circle, color: Colors.white, size: 32),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Center(
            child: Text(
              'Password Reset!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Description
          Center(
            child: Text(
              'Your password has been reset successfully. You can now sign in with your new password.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: mutedColor, height: 1.5),
            ),
          ),
          const SizedBox(height: 28),

          // Go to login button
          GradientButton(
            text: 'Go to Login',
            onPressed: () => context.go('/login'),
          ),
        ],
      ),
    );
  }
}
