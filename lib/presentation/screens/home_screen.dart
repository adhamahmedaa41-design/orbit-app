import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/validators.dart';
import '../widgets/orbit_logo.dart';
import '../widgets/badge_pill.dart';
import '../widgets/gradient_text.dart';
import '../widgets/gradient_button.dart';
import '../widgets/glass_card.dart';
import '../widgets/orbit_input.dart';
import '../../main.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _contactFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSending = false;

  static const List<IconData> _featureIcons = [
    Icons.favorite,
    Icons.people,
    Icons.shield,
    Icons.flash_on,
    Icons.show_chart,
  ];

  static const List<Color> _featureIconColors = [
    AppColors.red500,
    AppColors.accent,
    AppColors.red700,
    AppColors.red300,
    AppColors.crimson,
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _handleSendMessage() {
    if (!_contactFormKey.currentState!.validate()) return;
    setState(() => _isSending = true);
    // Simulate send delay
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isSending = false);
        _nameController.clear();
        _emailController.clear();
        _messageController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Message sent successfully!'),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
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
            top: -60,
            right: -40,
            child: _buildBlurCircle(120),
          ),
          Positioned(
            top: 300,
            left: -50,
            child: _buildBlurCircle(100),
          ),
          Positioned(
            bottom: 200,
            right: -30,
            child: _buildBlurCircle(110),
          ),
          Positioned(
            bottom: -40,
            left: 60,
            child: _buildBlurCircle(100),
          ),

          // Main content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 40),

                  // Hero section
                  _buildHeroSection(textColor, mutedColor),

                  const SizedBox(height: 60),

                  // Features section
                  _buildFeaturesSection(textColor, mutedColor),

                  const SizedBox(height: 60),

                  // Contact form section
                  _buildContactSection(textColor, mutedColor),

                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),
        ],
      ),
    ));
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

  Widget _buildHeroSection(Color textColor, Color mutedColor) {
    final isAr = ref.watch(languageProvider).languageCode == 'ar';
    return Column(
      children: [
        const OrbitLogo(fontSize: 36),
        const SizedBox(height: 20),

        BadgePill(
          text: AppConstants.badgeText,
          icon: Icons.shield,
        ),
        const SizedBox(height: 24),

        // Headline
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Always ',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                  height: 1.2,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        GradientText(
          text: 'around you',
          style: const TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 16),

        // Subtitle
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            AppConstants.subtext,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: mutedColor,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 28),

        // Get Started button
        GradientButton(
          text: isAr ? 'ابدأ الآن' : 'Get Started',
          icon: Icons.arrow_forward,
          onPressed: () => context.go('/login'),
          width: 200,
        ),
      ],
    );
  }

  Widget _buildFeaturesSection(Color textColor, Color mutedColor) {
    final isAr = ref.watch(languageProvider).languageCode == 'ar';
    return Column(
      children: [
        Text(
          isAr ? 'المميزات' : 'Features',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isAr ? 'كل ما تحتاجه للبقاء آمناً' : 'Everything you need to stay safe',
          style: TextStyle(fontSize: 14, color: mutedColor),
        ),
        const SizedBox(height: 24),
        ...List.generate(AppConstants.features.length, (index) {
          final feature = AppConstants.features[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: GlassCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon in colored circle
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _featureIconColors[index].withOpacity(0.15),
                    ),
                    child: Icon(
                      _featureIcons[index],
                      color: _featureIconColors[index],
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          feature['title']!,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          feature['description']!,
                          style: TextStyle(
                            fontSize: 13,
                            color: mutedColor,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
              .animate()
              .fadeIn(
                delay: Duration(milliseconds: 100 * index),
                duration: const Duration(milliseconds: 400),
              )
              .slideY(
                begin: 0.2,
                end: 0,
                delay: Duration(milliseconds: 100 * index),
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOut,
              );
        }),
      ],
    );
  }

  Widget _buildContactSection(Color textColor, Color mutedColor) {
    return Column(
      children: [
        Text(
          AppConstants.contactSectionTitle,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppConstants.contactSectionSubtitle,
          style: TextStyle(fontSize: 14, color: mutedColor),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        GlassCard(
          child: Form(
            key: _contactFormKey,
            child: Column(
              children: [
                OrbitInput(
                  controller: _nameController,
                  hintText: 'Your Name',
                  prefixIcon: Icons.person_outline,
                  validator: Validators.name,
                ),
                const SizedBox(height: 16),
                OrbitInput(
                  controller: _emailController,
                  hintText: 'Your Email',
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),
                OrbitInput(
                  controller: _messageController,
                  hintText: 'Your Message',
                  prefixIcon: Icons.chat_bubble_outline,
                  maxLines: 4,
                  validator: (v) => Validators.required(v, 'Message'),
                ),
                const SizedBox(height: 20),
                GradientButton(
                  text: 'Send Message',
                  icon: Icons.send,
                  isLoading: _isSending,
                  loadingText: 'Sending...',
                  onPressed: _handleSendMessage,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
