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

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _isLoading = false;
  bool _isSent = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSendResetLink() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await ref
          .read(authRepoProvider)
          .forgotPassword(email: _emailController.text.trim());

      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isSent = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Failed to send reset link. Please try again.';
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
            top: -50,
            right: -30,
            child: _buildBlurCircle(110),
          ),
          Positioned(
            bottom: 80,
            left: -40,
            child: _buildBlurCircle(100),
          ),
          Positioned(
            bottom: -20,
            right: 60,
            child: _buildBlurCircle(120),
          ),

          // Main content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: _isSent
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
                'Forgot Password',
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
                'Enter your email address and we\'ll send you a link to reset your password.',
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

            // Email input
            OrbitInput(
              controller: _emailController,
              hintText: 'Email Address',
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
            ),
            const SizedBox(height: 24),

            // Submit button
            GradientButton(
              text: 'Send Reset Link',
              isLoading: _isLoading,
              loadingText: 'Sending...',
              onPressed: _handleSendResetLink,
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
          // Mail icon in gradient circle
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
              child: const Icon(Icons.mail_outline, color: Colors.white, size: 32),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Center(
            child: Text(
              'Check Your Email',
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
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: TextStyle(fontSize: 14, color: mutedColor, height: 1.5),
                children: [
                  const TextSpan(
                      text:
                          'We\'ve sent a password reset link to '),
                  TextSpan(
                    text: _emailController.text.trim(),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.darkForegroundSecondary
                          : AppColors.lightForegroundSecondary,
                    ),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Expiry note
          Center(
            child: Text(
              'The link will expire in 1 hour.',
              style: TextStyle(color: mutedColor, fontSize: 12),
            ),
          ),
          const SizedBox(height: 28),

          // Back to login button
          GradientButton(
            text: 'Back to Login',
            onPressed: () => context.go('/login'),
          ),
        ],
      ),
    );
  }
}
