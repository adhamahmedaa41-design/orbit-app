import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/validators.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_card.dart';
import '../widgets/gradient_button.dart';
import '../widgets/orbit_input.dart';
import '../widgets/error_banner.dart';

class VerifyOtpScreen extends ConsumerStatefulWidget {
  final String email;

  const VerifyOtpScreen({super.key, required this.email});

  @override
  ConsumerState<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends ConsumerState<VerifyOtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  bool _isResending = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _handleVerifyOtp() async {
    if (!_formKey.currentState!.validate()) return;
    ref.read(authProvider.notifier).clearError();

    try {
      await ref.read(authProvider.notifier).verifyOtp(
        email: widget.email,
        otp: _otpController.text.trim(),
      );

      if (!mounted) return;
      context.go('/dashboard');
    } catch (_) {
      // Error is set in AuthState by the notifier
    }
  }

  Future<void> _handleResendOtp() async {
    setState(() => _isResending = true);
    try {
      await ref.read(authRepoProvider).resendOtp(email: widget.email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Verification code resent!'),
          backgroundColor: AppColors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to resend code. Please try again.'),
          backgroundColor: AppColors.destructive,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.darkForeground : AppColors.lightForeground;
    final mutedColor = isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted;
    final secondaryColor =
        isDark ? AppColors.darkForegroundSecondary : AppColors.lightForegroundSecondary;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Stack(
        children: [
          Positioned(
            top: -40,
            left: -30,
            child: _buildBlurCircle(110),
          ),
          Positioned(
            bottom: 120,
            right: -40,
            child: _buildBlurCircle(100),
          ),
          Positioned(
            bottom: -30,
            left: 50,
            child: _buildBlurCircle(120),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: AuthCard(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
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
                              child: const Icon(Icons.shield, color: Colors.white, size: 32),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Center(
                            child: Text(
                              AppConstants.otpTitle,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Center(
                            child: RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                style: TextStyle(fontSize: 14, color: mutedColor, height: 1.5),
                                children: [
                                  const TextSpan(text: "We've sent a 6-digit code to "),
                                  TextSpan(
                                    text: widget.email,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: secondaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),
                          if (authState.error != null) ...[
                            ErrorBanner(
                              message: authState.error!,
                              onDismiss: () => ref.read(authProvider.notifier).clearError(),
                            ),
                            const SizedBox(height: 16),
                          ],
                          OrbitInput(
                            controller: _otpController,
                            hintText: '000000',
                            keyboardType: TextInputType.number,
                            validator: Validators.otp,
                            textStyle: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                              letterSpacing: 12,
                            ),
                          ),
                          const SizedBox(height: 24),
                          GradientButton(
                            text: 'Verify Email',
                            isLoading: authState.isLoading,
                            loadingText: 'Verifying...',
                            onPressed: _handleVerifyOtp,
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Didn't receive a code? ",
                                style: TextStyle(color: mutedColor, fontSize: 14),
                              ),
                              InkWell(
                                onTap: _isResending ? null : _handleResendOtp,
                                borderRadius: BorderRadius.circular(4),
                                child: Text(
                                  _isResending ? 'Sending...' : 'Resend Code',
                                  style: TextStyle(
                                    color: AppColors.crimson,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: Text(
                              AppConstants.otpExpiry,
                              style: TextStyle(color: mutedColor, fontSize: 12),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Center(
                            child: InkWell(
                              onTap: () => context.go('/login'),
                              borderRadius: BorderRadius.circular(4),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                child: Text(
                                  'Back to Login',
                                  style: TextStyle(
                                    color: mutedColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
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
}
