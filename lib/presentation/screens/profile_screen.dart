import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_colors.dart';
import '../providers/auth_provider.dart';
import '../../main.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _loading = true;
  bool _saving = false;

  late TextEditingController _firstName;
  late TextEditingController _lastName;
  late TextEditingController _phone;
  late TextEditingController _nationality;
  late TextEditingController _address;
  late TextEditingController _city;

  String _email = '';
  String _gender = '';
  Map<String, dynamic>? _assignedDoctor;

  final _genders = ['Male', 'Female', 'Other', 'Prefer not to say'];

  @override
  void initState() {
    super.initState();
    _firstName = TextEditingController();
    _lastName = TextEditingController();
    _phone = TextEditingController();
    _nationality = TextEditingController();
    _address = TextEditingController();
    _city = TextEditingController();
    _loadProfile();
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _nationality.dispose();
    _address.dispose();
    _city.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final api = ref.read(apiServiceProvider);
      final res = await api.get('/api/users/me');
      final u = res.data['user'] as Map<String, dynamic>;
      setState(() {
        _firstName.text = u['firstName'] ?? '';
        _lastName.text = u['lastName'] ?? '';
        _phone.text = u['phone'] ?? '';
        _email = u['email'] ?? '';
        _gender = u['gender'] ?? '';
        _nationality.text = u['nationality'] ?? '';
        _address.text = u['address'] ?? '';
        _city.text = u['city'] ?? '';
        _assignedDoctor = u['assignedDoctor'] as Map<String, dynamic>?;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final api = ref.read(apiServiceProvider);
      await api.put('/api/users/profile', data: {
        'firstName': _firstName.text,
        'lastName': _lastName.text,
        'phone': _phone.text,
        'gender': _gender,
        'nationality': _nationality.text,
        'address': _address.text,
        'city': _city.text,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile saved successfully!'),
            backgroundColor: AppColors.crimson,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Failed to save profile')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAr = ref.watch(languageProvider).languageCode == 'ar';
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final textPrimary = isDark ? AppColors.darkForeground : AppColors.lightForeground;
    final textMuted = isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.08);
    final insetColor = isDark ? AppColors.darkInset : AppColors.lightInset;

    if (_loading) {
      return Scaffold(
        backgroundColor: bg,
        body: const Center(child: CircularProgressIndicator(color: AppColors.crimson)),
      );
    }

    final avatarInitial =
        _firstName.text.isNotEmpty ? _firstName.text[0].toUpperCase() : 'U';

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        title: Text(
          isAr ? 'ملفي الشخصي' : 'My Profile',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Avatar
            Center(
              child: Container(
                width: 90,
                height: 90,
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
                    avatarInitial,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Form card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: _field(isAr ? 'الاسم الأول' : 'First Name', _firstName, insetColor, textMuted, isDark)),
                      const SizedBox(width: 12),
                      Expanded(child: _field(isAr ? 'اسم العائلة' : 'Last Name', _lastName, insetColor, textMuted, isDark)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _field(isAr ? 'البريد الإلكتروني' : 'Email',
                      TextEditingController(text: _email), insetColor, textMuted, isDark,
                      readOnly: true),
                  const SizedBox(height: 14),
                  _field(isAr ? 'الهاتف' : 'Phone', _phone, insetColor, textMuted, isDark),
                  const SizedBox(height: 14),
                  _field(isAr ? 'الجنسية' : 'Nationality', _nationality, insetColor, textMuted, isDark),
                  const SizedBox(height: 14),
                  _field(isAr ? 'العنوان' : 'Address', _address, insetColor, textMuted, isDark),
                  const SizedBox(height: 14),
                  _field(isAr ? 'المدينة' : 'City', _city, insetColor, textMuted, isDark),
                  const SizedBox(height: 14),

                  // Gender dropdown
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isAr ? 'الجنس' : 'Gender',
                          style: TextStyle(
                              fontSize: 12,
                              color: textMuted,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: insetColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButton<String>(
                          value: _gender.isEmpty ? null : _gender,
                          isExpanded: true,
                          underline: const SizedBox.shrink(),
                          hint: Text('—', style: TextStyle(color: textMuted, fontSize: 14)),
                          dropdownColor: surface,
                          style: TextStyle(
                              color: isDark ? Colors.white : Colors.black87,
                              fontSize: 14),
                          items: _genders
                              .map((g) => DropdownMenuItem(
                                  value: g,
                                  child: Text(g,
                                      style: TextStyle(
                                          color: isDark
                                              ? Colors.white
                                              : Colors.black87))))
                              .toList(),
                          onChanged: (v) => setState(() => _gender = v ?? ''),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Assigned Doctor
            if (_assignedDoctor != null)
              GestureDetector(
                onTap: () async {
                  final phone = _assignedDoctor!['phone'] ?? '';
                  if (phone.isNotEmpty) {
                    final uri = Uri.parse('tel:$phone');
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri);
                    }
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.crimson.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: AppColors.crimson.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isAr ? 'الطبيب المعين' : 'Assigned Doctor',
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.crimson,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _assignedDoctor!['name'] ?? '',
                              style: TextStyle(
                                  color: textPrimary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15),
                            ),
                            Text(
                              '${_assignedDoctor!['specialty'] ?? ''} · ${_assignedDoctor!['phone'] ?? ''}',
                              style: TextStyle(color: textMuted, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.crimson,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.phone_enabled_rounded,
                            color: Colors.white, size: 20),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 20),

            // Save button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppColors.crimson,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Text(
                        isAr ? 'حفظ التغييرات' : 'Save Changes',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15),
                      ),
              ),
            ),
          ],
        ),
      ),
    ));
  }

  Widget _field(
    String label,
    TextEditingController ctrl,
    Color insetColor,
    Color textMuted,
    bool isDark, {
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 12,
                color: textMuted,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          readOnly: readOnly,
          style: TextStyle(
              color: isDark ? Colors.white : Colors.black87, fontSize: 14),
          decoration: InputDecoration(
            filled: true,
            fillColor: insetColor,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          ),
        ),
      ],
    );
  }
}
