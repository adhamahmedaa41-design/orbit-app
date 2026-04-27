import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/app_colors.dart';
import '../providers/auth_provider.dart';
import '../../main.dart';

class DoctorPortalScreen extends ConsumerStatefulWidget {
  const DoctorPortalScreen({super.key});

  @override
  ConsumerState<DoctorPortalScreen> createState() => _DoctorPortalScreenState();
}

class _DoctorPortalScreenState extends ConsumerState<DoctorPortalScreen> {
  List<Map<String, dynamic>> _patients = [];
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _selectedPatient;

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  Future<void> _loadPatients() async {
    setState(() { _loading = true; _error = null; });
    try {
      final api = ref.read(apiServiceProvider);
      final res = await api.get('/api/doctors/my-patients');
      final raw = res.data is List
          ? res.data as List
          : (res.data['patients'] as List? ?? const []);
      setState(() {
        _patients = raw
            .map<Map<String, dynamic>>((p) => Map<String, dynamic>.from(p as Map))
            .toList();
        _loading = false;
      });
    } catch (e) {
      setState(() { _error = 'Failed to load patients'; _loading = false; });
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

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          elevation: 0,
          title: Text(
            isAr ? 'بوابة الطبيب' : 'Doctor Portal',
            style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.refresh, color: textPrimary),
              onPressed: _loadPatients,
            ),
          ],
        ),
        body: _selectedPatient != null
            ? _buildPatientDetail(isDark, isAr, textPrimary, textMuted, surface, borderColor)
            : _buildPatientList(isDark, isAr, textPrimary, textMuted, surface, borderColor),
      ),
    );
  }

  Widget _buildPatientList(bool isDark, bool isAr, Color textPrimary, Color textMuted,
      Color surface, Color borderColor) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.crimson));
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: AppColors.crimson, size: 48),
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: textMuted)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadPatients,
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.crimson),
              child: Text(isAr ? 'إعادة المحاولة' : 'Retry',
                  style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }
    if (_patients.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.people_outline, color: textMuted, size: 64),
            const SizedBox(height: 16),
            Text(isAr ? 'لا يوجد مرضى مرتبطون بك' : 'No patients assigned to you',
                style: TextStyle(color: textMuted, fontSize: 16)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      color: AppColors.crimson,
      onRefresh: _loadPatients,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _patients.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) => _patientCard(_patients[i], isDark, textPrimary, textMuted, surface, borderColor),
      ),
    );
  }

  Widget _patientCard(Map<String, dynamic> p, bool isDark, Color textPrimary, Color textMuted,
      Color surface, Color borderColor) {
    final hr = p['lastHeartRate'];
    final battery = p['batteryLevel'];
    final name = (p['name'] as String?)?.trim() ??
        '${p['firstName'] ?? ''} ${p['lastName'] ?? ''}'.trim();
    final lastActive = p['lastActive'];
    final isOnline = lastActive != null &&
        DateTime.tryParse(lastActive.toString()) != null &&
        DateTime.now()
                .difference(DateTime.parse(lastActive.toString()))
                .inSeconds <
            30;

    return GestureDetector(
      onTap: () => setState(() => _selectedPatient = p),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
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
                  name.isNotEmpty ? name[0].toUpperCase() : 'P',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(name.isEmpty ? (p['email'] ?? 'Patient') : name,
                          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(width: 8),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isOnline ? AppColors.green : textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(p['email'] ?? '', style: TextStyle(color: textMuted, fontSize: 12)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (hr != null) ...[
                        Icon(Icons.favorite, color: AppColors.crimson, size: 14),
                        const SizedBox(width: 3),
                        Text('$hr bpm', style: TextStyle(color: textMuted, fontSize: 12)),
                        const SizedBox(width: 12),
                      ],
                      if (battery != null) ...[
                        Icon(Icons.battery_charging_full, color: AppColors.green, size: 14),
                        const SizedBox(width: 3),
                        Text('$battery%', style: TextStyle(color: textMuted, fontSize: 12)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientDetail(bool isDark, bool isAr, Color textPrimary, Color textMuted,
      Color surface, Color borderColor) {
    final p = _selectedPatient!;
    final hr = p['lastHeartRate'];
    final location = p['lastLocation'] as Map<String, dynamic>?;
    final name = (p['name'] as String?)?.trim() ??
        '${p['firstName'] ?? ''} ${p['lastName'] ?? ''}'.trim();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back button
          GestureDetector(
            onTap: () => setState(() => _selectedPatient = null),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.arrow_back_ios, color: AppColors.crimson, size: 16),
                Text(isAr ? 'العودة' : 'Back',
                    style: const TextStyle(color: AppColors.crimson, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Patient header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppColors.crimson, AppColors.red800],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : 'P',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name.isEmpty ? (p['email'] ?? '') : name,
                          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
                      Text(p['email'] ?? '', style: TextStyle(color: textMuted, fontSize: 13)),
                      if (p['phone'] != null)
                        Text(p['phone'], style: TextStyle(color: textMuted, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Vitals
          if (hr != null) ...[
            Text(isAr ? 'آخر بيانات صحية' : 'Latest Vitals',
                style: TextStyle(color: textPrimary, fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 8),
            _vitalCard(
              Icons.favorite,
              isAr ? 'معدل ضربات القلب' : 'Heart Rate',
              '$hr bpm',
              AppColors.crimson,
              surface,
              borderColor,
            ),
            const SizedBox(height: 12),
          ],

          // Location
          if (location != null) ...[
            Text(isAr ? 'آخر موقع' : 'Last Known Location',
                style: TextStyle(color: textPrimary, fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Icon(Icons.location_on, color: AppColors.crimson, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${(location['lat'] ?? location['latitude'])?.toStringAsFixed(5) ?? '--'}, '
                      '${(location['lng'] ?? location['longitude'])?.toStringAsFixed(5) ?? '--'}',
                      style: TextStyle(color: textMuted, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Basic info
          Text(isAr ? 'معلومات المريض' : 'Patient Info',
              style: TextStyle(color: textPrimary, fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                _infoRow(isAr ? 'الجنس' : 'Gender', p['gender'] ?? '--', textPrimary, textMuted),
                _infoRow(isAr ? 'الجنسية' : 'Nationality', p['nationality'] ?? '--', textPrimary, textMuted),
                _infoRow(isAr ? 'المدينة' : 'City', p['city'] ?? '--', textPrimary, textMuted),
                _infoRow(isAr ? 'كود السوار' : 'Bracelet Code', p['braceletCode'] ?? '--', textPrimary, textMuted),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _vitalCard(IconData icon, String label, String value, Color color,
      Color surface, Color borderColor) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 11)),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, Color textPrimary, Color textMuted) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: textMuted, fontSize: 13)),
          Text(value, style: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
