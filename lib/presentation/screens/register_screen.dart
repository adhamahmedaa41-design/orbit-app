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
import '../widgets/gradient_button.dart';
import '../widgets/orbit_input.dart';
import '../widgets/error_banner.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _braceletController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _otpController = TextEditingController();

  int _step = 1;
  String _email = '';
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isResending = false;

  // Doctor selection
  List<Map<String, dynamic>> _doctors = [];
  String? _selectedDoctorId;
  bool _loadingDoctors = false;

  @override
  void initState() {
    super.initState();
    _fetchDoctors();
  }

  Future<void> _fetchDoctors() async {
    setState(() => _loadingDoctors = true);
    try {
      final doctors = await ref.read(authRepoProvider).getDoctors();
      if (mounted) {
        setState(() {
          _doctors = doctors;
          _loadingDoctors = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingDoctors = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _braceletController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_step1FormKey.currentState!.validate()) return;
    ref.read(authProvider.notifier).clearError();

    try {
      // Split name into firstName and lastName for the backend
      final nameParts = _nameController.text.trim().split(RegExp(r'\s+'));
      final firstName = nameParts.first;
      final lastName = nameParts.length > 1
          ? nameParts.sublist(1).join(' ')
          : firstName; // Use firstName as lastName if only one name given

      await ref.read(authProvider.notifier).register(
        firstName: firstName,
        lastName: lastName,
        email: _emailController.text.trim(),
        braceletCode: _braceletController.text.trim(),
        password: _passwordController.text,
        doctorId: _selectedDoctorId,
      );

      if (!mounted) return;
      setState(() {
        _email = _emailController.text.trim();
        _step = 2;
      });
    } catch (_) {
      // Error is set in AuthState by the notifier
    }
  }

  Future<void> _handleVerifyOtp() async {
    if (!_step2FormKey.currentState!.validate()) return;
    ref.read(authProvider.notifier).clearError();

    try {
      await ref.read(authProvider.notifier).verifyOtp(
        email: _email,
        otp: _otpController.text.trim(),
      );

      if (!mounted) return;
      context.go('/dashboard');
    } catch (_) {
      // Error is set in AuthState by the notifier
    }
  }

  Future<void> _handleResendOtp() async {
    final l = AppLocalizations.of(context)!;
    setState(() => _isResending = true);
    try {
      await ref.read(authRepoProvider).resendOtp(email: _email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.authResendSuccess),
          backgroundColor: AppColors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.authResendFailed),
          backgroundColor: AppColors.crimson,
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
    final l = AppLocalizations.of(context)!;
    final authState = ref.watch(authProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAr = ref.watch(languageProvider).languageCode == 'ar';

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        body: Stack(
          children: [
            // Decorative blurred background circles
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

            // Main content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: _step == 1
                        ? _buildStep1(l, authState, isDark)
                        : _buildStep2(l, authState, isDark),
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

  Widget _buildStep1(AppLocalizations l, AuthState authState, bool isDark) {
    final textColor = isDark ? AppColors.darkForeground : AppColors.lightForeground;
    final mutedColor = isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted;

    return AuthCard(
      child: Form(
        key: _step1FormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Center(
              child: Text(
                l.authCreateAccount,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                AppConstants.registerSubtitle,
                style: TextStyle(fontSize: 14, color: mutedColor),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 28),

            // Error banner
            if (authState.error != null) ...[
              ErrorBanner(
                message: authState.error!,
                onDismiss: () => ref.read(authProvider.notifier).clearError(),
              ),
              const SizedBox(height: 16),
            ],

            // Name
            OrbitInput(
              controller: _nameController,
              hintText: l.authFullName,
              prefixIcon: Icons.person_outline,
              validator: Validators.name,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            // Email
            OrbitInput(
              controller: _emailController,
              hintText: l.authEmail,
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
            ),
            const SizedBox(height: 16),

            // Bracelet Code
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
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4),
              child: Text(
                AppConstants.braceletFieldHelper,
                style: TextStyle(color: mutedColor, fontSize: 12),
              ),
            ),
            const SizedBox(height: 16),

            // Doctor Selection Dropdown
            _buildDoctorDropdown(l, isDark, mutedColor),
            const SizedBox(height: 16),

            // Password
            OrbitInput(
              controller: _passwordController,
              hintText: l.authPassword,
              prefixIcon: Icons.lock_outline,
              obscureText: _obscurePassword,
              validator: Validators.password,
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
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4),
              child: Text(
                AppConstants.passwordHelper,
                style: TextStyle(color: mutedColor, fontSize: 12),
              ),
            ),
            const SizedBox(height: 16),

            // Confirm Password
            OrbitInput(
              controller: _confirmPasswordController,
              hintText: l.authConfirmPassword,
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
              text: l.authCreateAccount,
              isLoading: authState.isLoading,
              loadingText: l.authCreatingAccount,
              onPressed: _handleRegister,
            ),
            const SizedBox(height: 20),

            // Login link
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${l.authHasAccount} ',
                  style: TextStyle(color: mutedColor, fontSize: 14),
                ),
                InkWell(
                  onTap: () => context.go('/login'),
                  borderRadius: BorderRadius.circular(4),
                  child: Text(
                    l.authSignIn,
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
      ),
    );
  }

  Widget _buildDoctorDropdown(AppLocalizations l, bool isDark, Color mutedColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.authSelectDoctor,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: mutedColor,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkInset : AppColors.lightInset,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.06)
                  : Colors.black.withOpacity(0.08),
            ),
          ),
          child: _loadingDoctors
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Center(
                    child: SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.crimson),
                    ),
                  ),
                )
              : DropdownButtonHideUnderline(
                  child: DropdownButton<String?>(
                    value: _selectedDoctorId,
                    isExpanded: true,
                    hint: Text(
                      l.authDoctorPlaceholder,
                      style: TextStyle(color: mutedColor, fontSize: 14),
                    ),
                    icon: Icon(Icons.medical_services_outlined, color: AppColors.crimson, size: 20),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(
                          l.authDoctorPlaceholder,
                          style: TextStyle(color: mutedColor, fontSize: 14),
                        ),
                      ),
                      ..._doctors.map((doc) {
                        final name = '${doc['firstName'] ?? ''} ${doc['lastName'] ?? ''}'.trim();
                        final specialty = doc['specialty'] ?? '';
                        final id = doc['_id'] ?? doc['id'] ?? '';
                        return DropdownMenuItem<String?>(
                          value: id.toString(),
                          child: Text(
                            specialty.isNotEmpty ? '$name ($specialty)' : name,
                            style: TextStyle(fontSize: 14),
                          ),
                        );
                      }),
                    ],
                    onChanged: (v) => setState(() => _selectedDoctorId = v),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildStep2(AppLocalizations l, AuthState authState, bool isDark) {
    final textColor = isDark ? AppColors.darkForeground : AppColors.lightForeground;
    final mutedColor = isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted;
    final secondaryColor =
        isDark ? AppColors.darkForegroundSecondary : AppColors.lightForegroundSecondary;

    return AuthCard(
      child: Form(
        key: _step2FormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Shield icon in gradient circle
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

            // Title
            Center(
              child: Text(
                l.authVerifyEmail,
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
                    TextSpan(text: '${l.authCodeSentTo} '),
                    TextSpan(
                      text: _email,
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

            // Error banner
            if (authState.error != null) ...[
              ErrorBanner(
                message: authState.error!,
                onDismiss: () => ref.read(authProvider.notifier).clearError(),
              ),
              const SizedBox(height: 16),
            ],

            // OTP input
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

            // Verify button
            GradientButton(
              text: l.authVerifyEmail,
              isLoading: authState.isLoading,
              loadingText: l.authVerifying,
              onPressed: _handleVerifyOtp,
            ),
            const SizedBox(height: 20),

            // Resend code
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${l.authDidntReceive} ',
                  style: TextStyle(color: mutedColor, fontSize: 14),
                ),
                InkWell(
                  onTap: _isResending ? null : _handleResendOtp,
                  borderRadius: BorderRadius.circular(4),
                  child: Text(
                    _isResending ? l.authSending : l.authResendCode,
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

            // Expiry note
            Center(
              child: Text(
                AppConstants.otpExpiry,
                style: TextStyle(color: mutedColor, fontSize: 12),
              ),
            ),
            const SizedBox(height: 16),

            // Back to registration
            Center(
              child: InkWell(
                onTap: () {
                  ref.read(authProvider.notifier).clearError();
                  _otpController.clear();
                  setState(() => _step = 1);
                },
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  child: Text(
                    l.authBackToRegister,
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
    );
  }
}
