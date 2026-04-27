import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../providers/auth_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_button.dart';
import '../widgets/orbit_input.dart';
import '../widgets/orbit_logo.dart';

class EmergencyPortalScreen extends ConsumerStatefulWidget {
  const EmergencyPortalScreen({super.key});

  @override
  ConsumerState<EmergencyPortalScreen> createState() => _EmergencyPortalScreenState();
}

class _EmergencyPortalScreenState extends ConsumerState<EmergencyPortalScreen> {
  final _codeCtrl = TextEditingController();
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _patientInfo;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  const OrbitLogo(fontSize: 36),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.crimson.withOpacity(0.1),
                    ),
                    child: Icon(Icons.shield, color: AppColors.crimson, size: 40),
                  ),
                  const SizedBox(height: 16),
                  Text(AppConstants.portalTitle,
                      style: Theme.of(context).textTheme.displaySmall,
                      textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(
                    AppConstants.portalSubtext,
                    style: TextStyle(
                      color: isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  OrbitInput(
                    controller: _codeCtrl,
                    hintText: 'Enter Bracelet Code',
                    prefixIcon: Icons.shield_outlined,
                    textCapitalization: TextCapitalization.characters,
                    textStyle: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 18,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),

                  GradientButton(
                    text: 'Access Patient Information',
                    isLoading: _isLoading,
                    loadingText: 'Searching...',
                    onPressed: _search,
                  ),
                  const SizedBox(height: 16),

                  if (_error != null)
                    GlassCard(
                      borderColor: AppColors.destructive,
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, color: AppColors.destructive, size: 24),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _error!,
                              style: TextStyle(color: AppColors.destructive),
                            ),
                          ),
                        ],
                      ),
                    ),

                  if (_patientInfo != null) _buildPatientCard(),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPatientCard() {
    final info = _patientInfo!;
    final name = info['name'] ?? 'Unknown';
    final braceletCode = info['braceletCode'] ?? '';
    final phone = info['phone'] ?? '';
    final email = info['email'] ?? '';

    return GlassCard(
      margin: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.crimson.withOpacity(0.2),
                radius: 24,
                child: Icon(Icons.person_outline, color: AppColors.crimson, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18)),
                    Text(braceletCode,
                        style: TextStyle(
                            color: AppColors.darkForegroundMuted,
                            fontFamily: 'monospace',
                            fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (phone.isNotEmpty)
            _infoRow(Icons.phone, phone, () => _launchUrl('tel:$phone')),
          if (email.isNotEmpty)
            _infoRow(Icons.email, email, () => _launchUrl('mailto:$email')),
          const SizedBox(height: 12),
          GradientButton(
            text: 'Copy Shareable Link',
            icon: Icons.copy,
            onPressed: () {
              final code = _patientInfo?['braceletCode'] ?? '';
              final link = 'orbit://emergency?code=$code';
              Clipboard.setData(ClipboardData(text: link));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Link copied to clipboard'), backgroundColor: AppColors.green),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(icon, color: AppColors.crimson, size: 18),
            const SizedBox(width: 8),
            Text(text, style: TextStyle(color: AppColors.crimson, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Future<void> _search() async {
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _patientInfo = null;
    });

    try {
      final result = await ref.read(sosRepoProvider).getPublicPatientInfo(code);
      setState(() {
        _patientInfo = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Patient not found. Please verify the bracelet code.';
        _isLoading = false;
      });
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}
