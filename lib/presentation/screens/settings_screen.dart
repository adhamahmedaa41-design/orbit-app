import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/app_colors.dart';
import '../../data/models/settings_model.dart';
import '../providers/settings_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_button.dart';
import '../widgets/error_banner.dart';
import '../widgets/toggle_switch.dart';
import '../../main.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _darkMode = true;
  bool _profileVisible = true;
  bool _locationSharing = true;
  final _highHrCtrl = TextEditingController(text: '120');
  final _lowHrCtrl = TextEditingController(text: '50');
  final _geofenceCtrl = TextEditingController(text: '1000');
  final _inactivityCtrl = TextEditingController(text: '3600');
  // Geofence coordinate controllers
  final _minLatCtrl = TextEditingController(text: '30.0');
  final _maxLatCtrl = TextEditingController(text: '31.0');
  final _minLngCtrl = TextEditingController(text: '31.0');
  final _maxLngCtrl = TextEditingController(text: '32.0');
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _loadSettings());
  }

  Future<void> _loadSettings() async {
    await ref.read(settingsProvider.notifier).fetch();
    final s = ref.read(settingsProvider).settings;
    if (s != null) {
      setState(() {
        _darkMode = s.darkMode;
        _profileVisible = s.privacy.profileVisible;
        _locationSharing = s.privacy.locationSharing;
        _highHrCtrl.text = s.safety.heartRateHighThreshold.toString();
        _lowHrCtrl.text = s.safety.heartRateLowThreshold.toString();
        _geofenceCtrl.text = s.safety.geofenceRadius.toString();
        _inactivityCtrl.text = s.safety.inactivityTimeout.toString();
        _minLatCtrl.text = s.safety.minLatitude.toString();
        _maxLatCtrl.text = s.safety.maxLatitude.toString();
        _minLngCtrl.text = s.safety.minLongitude.toString();
        _maxLngCtrl.text = s.safety.maxLongitude.toString();
      });
    }
  }

  @override
  void dispose() {
    _highHrCtrl.dispose();
    _lowHrCtrl.dispose();
    _geofenceCtrl.dispose();
    _inactivityCtrl.dispose();
    _minLatCtrl.dispose();
    _maxLatCtrl.dispose();
    _minLngCtrl.dispose();
    _maxLngCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settingsState = ref.watch(settingsProvider);
    final currentLocale = ref.watch(languageProvider);
    final isAr = currentLocale.languageCode == 'ar';

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(isAr ? 'الإعدادات' : 'Settings', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 24),

          if (settingsState.error != null) ...[
            ErrorBanner(message: settingsState.error!),
            const SizedBox(height: 16),
          ],

          // Language
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.language, color: AppColors.crimson, size: 20),
                    const SizedBox(width: 8),
                    Text(isAr ? 'اللغة' : 'Language',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(isAr ? 'العربية / English' : 'Arabic / English'),
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.darkInset
                            : AppColors.lightInset,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _langBtn('EN', !isAr, () =>
                              ref.read(languageProvider.notifier).setLanguage('en')),
                          _langBtn('AR', isAr, () =>
                              ref.read(languageProvider.notifier).setLanguage('ar')),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Appearance
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(_darkMode ? Icons.dark_mode : Icons.light_mode,
                        color: AppColors.crimson, size: 20),
                    const SizedBox(width: 8),
                    Text(isAr ? 'المظهر' : 'Appearance',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(isAr ? 'الوضع الداكن' : 'Dark Mode'),
                    CrimsonToggle(
                      value: _darkMode,
                      onChanged: (v) {
                        setState(() => _darkMode = v);
                        ref.read(themeProvider.notifier).setDarkMode(v);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Privacy
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.shield, color: AppColors.crimson, size: 20),
                    const SizedBox(width: 8),
                    Text(isAr ? 'الخصوصية' : 'Privacy',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(isAr ? 'الملف الشخصي مرئي' : 'Profile Visible'),
                    CrimsonToggle(
                      value: _profileVisible,
                      onChanged: (v) => setState(() => _profileVisible = v),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(isAr ? 'مشاركة الموقع' : 'Location Sharing'),
                    CrimsonToggle(
                      value: _locationSharing,
                      onChanged: (v) => setState(() => _locationSharing = v),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Safety Thresholds
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.favorite, color: AppColors.crimson, size: 20),
                    const SizedBox(width: 8),
                    Text(isAr ? 'حدود السلامة' : 'Safety Thresholds',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.6,
                  children: [
                    _thresholdField(isAr ? 'معدل ضربات مرتفع' : 'High Heart Rate', _highHrCtrl, 'bpm'),
                    _thresholdField(isAr ? 'معدل ضربات منخفض' : 'Low Heart Rate', _lowHrCtrl, 'bpm'),
                    _thresholdField(isAr ? 'نطاق الجيوفنس' : 'Geofence Radius', _geofenceCtrl, isAr ? 'متر' : 'meters'),
                    _thresholdField(isAr ? 'مهلة عدم النشاط' : 'Inactivity Timeout', _inactivityCtrl, isAr ? 'ثانية' : 'seconds'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Location Bounds (Geofence Coordinates)
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.location_on, color: AppColors.crimson, size: 20),
                    const SizedBox(width: 8),
                    Text(isAr ? 'حدود الموقع' : 'Location Bounds',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  isAr
                      ? 'حدد حدود المنطقة الآمنة. تُرسل تنبيهات عند خروج السوار خارج هذه الإحداثيات.'
                      : 'Define the safe area boundaries. Alerts fire when the bracelet goes outside these coordinates.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkForegroundMuted
                        : AppColors.lightForegroundMuted,
                  ),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.6,
                  children: [
                    _thresholdField(isAr ? 'أدنى خط عرض' : 'Min Latitude', _minLatCtrl, '°'),
                    _thresholdField(isAr ? 'أقصى خط عرض' : 'Max Latitude', _maxLatCtrl, '°'),
                    _thresholdField(isAr ? 'أدنى خط طول' : 'Min Longitude', _minLngCtrl, '°'),
                    _thresholdField(isAr ? 'أقصى خط طول' : 'Max Longitude', _maxLngCtrl, '°'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          GradientButton(
            text: isAr ? 'حفظ الإعدادات' : 'Save Settings',
            isLoading: _isSaving,
            loadingText: isAr ? 'جارٍ الحفظ...' : 'Saving...',
            onPressed: _save,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _reset,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.crimson.withOpacity(0.3)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(isAr ? 'إعادة الضبط' : 'Reset to Defaults',
                  style: TextStyle(color: AppColors.crimson)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    ));
  }

  Widget _langBtn(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.crimson : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : AppColors.darkForegroundMuted,
            fontWeight: active ? FontWeight.w700 : FontWeight.w400,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _thresholdField(String label, TextEditingController ctrl, String unit) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkInset
            : AppColors.lightInset,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: AppColors.darkForegroundMuted)),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: ctrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                    filled: false,
                  ),
                ),
              ),
              Text(unit, style: TextStyle(fontSize: 11, color: AppColors.darkForegroundMuted)),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      final current = ref.read(settingsProvider).settings ?? SettingsModel();
      await ref.read(settingsProvider.notifier).update(SettingsModel(
        usageMode: current.usageMode,
        notifications: current.notifications,
        privacy: SettingsPrivacy(
          profileVisible: _profileVisible,
          locationSharing: _locationSharing,
        ),
        safety: SettingsSafety(
          heartRateHighThreshold: int.tryParse(_highHrCtrl.text) ?? 120,
          heartRateLowThreshold: int.tryParse(_lowHrCtrl.text) ?? 50,
          geofenceRadius: int.tryParse(_geofenceCtrl.text) ?? 1000,
          inactivityTimeout: int.tryParse(_inactivityCtrl.text) ?? 3600,
          minLatitude: double.tryParse(_minLatCtrl.text) ?? 30.0,
          maxLatitude: double.tryParse(_maxLatCtrl.text) ?? 31.0,
          minLongitude: double.tryParse(_minLngCtrl.text) ?? 31.0,
          maxLongitude: double.tryParse(_maxLngCtrl.text) ?? 32.0,
        ),
        darkMode: _darkMode,
      ));
      if (mounted) {
        final ar = ref.read(languageProvider).languageCode == 'ar';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ar ? 'تم حفظ الإعدادات' : 'Settings saved'),
            backgroundColor: AppColors.green,
          ),
        );
      }
    } catch (_) {}
    if (mounted) setState(() => _isSaving = false);
  }

  void _reset() {
    setState(() {
      _darkMode = true;
      _profileVisible = true;
      _locationSharing = true;
      _highHrCtrl.text = '120';
      _lowHrCtrl.text = '50';
      _geofenceCtrl.text = '1000';
      _inactivityCtrl.text = '3600';
      _minLatCtrl.text = '30.0';
      _maxLatCtrl.text = '31.0';
      _minLngCtrl.text = '31.0';
      _maxLngCtrl.text = '32.0';
    });
    ref.read(themeProvider.notifier).setDarkMode(true);
  }
}
