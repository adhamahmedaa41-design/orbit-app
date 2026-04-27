import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_colors.dart';
import '../../data/models/health_model.dart';
import '../providers/auth_provider.dart';
import '../../main.dart';

class MedicalProfileScreen extends ConsumerStatefulWidget {
  const MedicalProfileScreen({super.key});

  @override
  ConsumerState<MedicalProfileScreen> createState() =>
      _MedicalProfileScreenState();
}

class _MedicalProfileScreenState extends ConsumerState<MedicalProfileScreen> {
  bool _loading = true;
  bool _saving = false;

  String _bloodType = '';
  String _height = '';
  String _weight = '';
  List<String> _allergies = [];
  List<String> _chronicDiseases = [];
  List<MedicationModel> _medications = [];
  List<SurgeryModel> _surgicalHistory = [];
  List<FamilyHistoryModel> _familyHistory = [];
  String _smokingStatus = 'Non-smoker';
  String _alcoholStatus = 'None';
  EmergencyContactModel _primaryContact = EmergencyContactModel();
  EmergencyContactModel _secondaryContact = EmergencyContactModel();
  List<VaccinationModel> _vaccinations = [];
  Map<String, dynamic>? _assignedDoctor;

  final _newAllergy = TextEditingController();
  final _newDisease = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _insuranceCtrl = TextEditingController();
  final _policyCtrl = TextEditingController();
  final _disabilityCtrl = TextEditingController();

  final _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  final _smokingOptions = ['Non-smoker', 'Former smoker', 'Occasional', 'Regular'];
  final _alcoholOptions = ['None', 'Occasional', 'Moderate', 'Heavy'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _newAllergy.dispose();
    _newDisease.dispose();
    _notesCtrl.dispose();
    _insuranceCtrl.dispose();
    _policyCtrl.dispose();
    _disabilityCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final api = ref.read(apiServiceProvider);
      final results = await Future.wait([
        api.get('/api/health'),
        api.get('/api/users/me'),
      ]);
      
      final healthRes = results[0];
      final userRes = results[1];

      final data = healthRes.data['health'] ?? healthRes.data;
      if (data != null) {
        final h = HealthModel.fromJson(data as Map<String, dynamic>);
        setState(() {
          _bloodType = h.bloodType;
          _height = h.height > 0 ? h.height.toStringAsFixed(0) : '';
          _weight = h.weight > 0 ? h.weight.toStringAsFixed(0) : '';
          _allergies = List.from(h.allergies);
          _chronicDiseases = List.from(h.chronicDiseases);
          _medications = List.from(h.medications);
          _surgicalHistory = List.from(h.surgicalHistory);
          _familyHistory = List.from(h.familyMedicalHistory);
          _smokingStatus = h.smokingStatus;
          _alcoholStatus = h.alcoholStatus;
          _primaryContact = h.primaryEmergencyContact;
          _secondaryContact = h.secondaryEmergencyContact;
          _vaccinations = List.from(h.vaccinationRecords);
          _notesCtrl.text = h.emergencyNotes;
          _insuranceCtrl.text = h.insuranceProvider;
          _policyCtrl.text = h.policyNumber;
          _disabilityCtrl.text = h.disability;
        });
      }

      final u = userRes.data['user'] as Map<String, dynamic>;
      setState(() {
        _assignedDoctor = u['assignedDoctor'] as Map<String, dynamic>?;
      });

    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final api = ref.read(apiServiceProvider);
      final h = double.tryParse(_height) ?? 0;
      final w = double.tryParse(_weight) ?? 0;
      final bmi = h > 0 ? w / ((h / 100) * (h / 100)) : 0.0;
      await api.put('/api/health', data: {
        'bloodType': _bloodType,
        'height': h,
        'weight': w,
        'bmi': bmi,
        'allergies': _allergies,
        'chronicDiseases': _chronicDiseases,
        'medications': _medications.map((m) => m.toJson()).toList(),
        'surgicalHistory': _surgicalHistory.map((s) => s.toJson()).toList(),
        'familyMedicalHistory': _familyHistory.map((f) => f.toJson()).toList(),
        'disability': _disabilityCtrl.text,
        'smokingStatus': _smokingStatus,
        'alcoholStatus': _alcoholStatus,
        'insuranceProvider': _insuranceCtrl.text,
        'policyNumber': _policyCtrl.text,
        'primaryEmergencyContact': _primaryContact.toJson(),
        'secondaryEmergencyContact': _secondaryContact.toJson(),
        'vaccinationRecords': _vaccinations.map((v) => v.toJson()).toList(),
        'emergencyNotes': _notesCtrl.text,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Medical profile saved!'),
              backgroundColor: AppColors.crimson),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Failed to save')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String get _bmi {
    final h = double.tryParse(_height) ?? 0;
    final w = double.tryParse(_weight) ?? 0;
    if (h <= 0 || w <= 0) return '—';
    return (w / ((h / 100) * (h / 100))).toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAr = ref.watch(languageProvider).languageCode == 'ar';
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final textPrimary =
        isDark ? AppColors.darkForeground : AppColors.lightForeground;
    final textMuted = isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted;

    if (_loading) {
      return Scaffold(
        backgroundColor: bg,
        body: const Center(
            child: CircularProgressIndicator(color: AppColors.crimson)),
      );
    }

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        title: Text(
          isAr ? 'الملف الطبي' : 'Medical Profile',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Vitals
          _section(isAr ? 'المعطيات الأساسية' : 'Vitals', isDark, [
            Row(children: [
              Expanded(child: _dropdownField(isAr ? 'فصيلة الدم' : 'Blood Type', _bloodType, _bloodTypes, isDark, (v) => setState(() => _bloodType = v ?? ''))),
              const SizedBox(width: 8),
              Expanded(child: _numField(isAr ? 'الطول' : 'Height cm', _height, isDark, (v) => setState(() => _height = v))),
              const SizedBox(width: 8),
              Expanded(child: _numField(isAr ? 'الوزن' : 'Weight kg', _weight, isDark, (v) => setState(() => _weight = v))),
              const SizedBox(width: 8),
              Expanded(child: _readonlyField('BMI', _bmi, isDark)),
            ]),
          ]),

          // Allergies
          _tagSection(isAr ? 'الحساسية' : 'Allergies', _allergies, _newAllergy, isDark, isAr,
              onAdd: () {
                if (_newAllergy.text.trim().isNotEmpty) {
                  setState(() { _allergies.add(_newAllergy.text.trim()); _newAllergy.clear(); });
                }
              },
              onRemove: (i) => setState(() => _allergies.removeAt(i))),

          // Chronic Diseases
          _tagSection(isAr ? 'الأمراض المزمنة' : 'Chronic Diseases', _chronicDiseases, _newDisease, isDark, isAr,
              onAdd: () {
                if (_newDisease.text.trim().isNotEmpty) {
                  setState(() { _chronicDiseases.add(_newDisease.text.trim()); _newDisease.clear(); });
                }
              },
              onRemove: (i) => setState(() => _chronicDiseases.removeAt(i))),

          // Medications
          _section(isAr ? 'الأدوية' : 'Medications', isDark, [
            ..._medications.asMap().entries.map((e) => _medicationRow(e.key, e.value, isDark, isAr)),
            _addBtn(isAr ? 'إضافة دواء' : 'Add Medication',
                () => setState(() => _medications.add(MedicationModel()))),
          ]),

          // Surgical History
          _section(isAr ? 'التاريخ الجراحي' : 'Surgical History', isDark, [
            ..._surgicalHistory.asMap().entries.map((e) => _surgeryRow(e.key, e.value, isDark, isAr)),
            _addBtn(isAr ? 'إضافة عملية' : 'Add Surgery',
                () => setState(() => _surgicalHistory.add(SurgeryModel()))),
          ]),

          // Family History
          _section(isAr ? 'تاريخ الأسرة الطبي' : 'Family Medical History', isDark, [
            ..._familyHistory.asMap().entries.map((e) => _familyRow(e.key, e.value, isDark, isAr)),
            _addBtn(isAr ? 'إضافة' : 'Add Entry',
                () => setState(() => _familyHistory.add(FamilyHistoryModel()))),
          ]),

          // Lifestyle & Insurance
          _section(isAr ? 'نمط الحياة والتأمين' : 'Lifestyle & Insurance', isDark, [
            Row(children: [
              Expanded(child: _dropdownField(isAr ? 'التدخين' : 'Smoking', _smokingStatus, _smokingOptions, isDark, (v) => setState(() => _smokingStatus = v ?? 'Non-smoker'))),
              const SizedBox(width: 8),
              Expanded(child: _dropdownField(isAr ? 'الكحول' : 'Alcohol', _alcoholStatus, _alcoholOptions, isDark, (v) => setState(() => _alcoholStatus = v ?? 'None'))),
            ]),
            const SizedBox(height: 10),
            _textField(isAr ? 'الإعاقة' : 'Disability / Special Needs', _disabilityCtrl, isDark),
            const SizedBox(height: 8),
            _textField(isAr ? 'شركة التأمين' : 'Insurance Provider', _insuranceCtrl, isDark),
            const SizedBox(height: 8),
            _textField(isAr ? 'رقم البوليصة' : 'Policy Number', _policyCtrl, isDark),
          ]),

          // Emergency contacts
          _section(isAr ? 'جهة الطوارئ الأساسية' : 'Primary Emergency Contact', isDark,
              [_contactFields(_primaryContact, isDark, isAr, (c) => setState(() => _primaryContact = c))]),
          _section(isAr ? 'جهة الطوارئ الثانوية' : 'Secondary Emergency Contact', isDark,
              [_contactFields(_secondaryContact, isDark, isAr, (c) => setState(() => _secondaryContact = c))]),

          // Vaccinations
          _section(isAr ? 'التطعينات' : 'Vaccinations', isDark, [
            ..._vaccinations.asMap().entries.map((e) => _vaccinationRow(e.key, e.value, isDark, isAr)),
            _addBtn(isAr ? 'إضافة تطعيم' : 'Add Vaccination',
                () => setState(() => _vaccinations.add(VaccinationModel()))),
          ]),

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
                margin: const EdgeInsets.only(bottom: 12),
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

          // Notes
          _section(isAr ? 'ملاحظات الطوارئ' : 'Emergency Notes', isDark, [
            TextField(
              controller: _notesCtrl,
              maxLines: 3,
              style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 14),
              decoration: InputDecoration(
                filled: true,
                fillColor: isDark ? AppColors.darkInset : AppColors.lightInset,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
          ]),

          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppColors.crimson,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text(isAr ? 'حفظ الملف الطبي' : 'Save Medical Profile',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    ));
  }

  // ── Layout helpers ────────────────────────────────────────────────────────────

  Widget _section(String title, bool isDark, List<Widget> children) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.08)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 11, color: AppColors.crimson, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
        const SizedBox(height: 12),
        ...children,
      ]),
    );
  }

  Widget _tagSection(String title, List<String> tags, TextEditingController ctrl,
      bool isDark, bool isAr, {required VoidCallback onAdd, required void Function(int) onRemove}) {
    return _section(title, isDark, [
      if (tags.isNotEmpty)
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: tags.asMap().entries.map((e) => Chip(
            label: Text(e.value, style: const TextStyle(fontSize: 12)),
            backgroundColor: AppColors.crimson.withValues(alpha: 0.12),
            labelStyle: const TextStyle(color: AppColors.crimson),
            side: BorderSide(color: AppColors.crimson.withValues(alpha: 0.3)),
            deleteIconColor: AppColors.crimson,
            onDeleted: () => onRemove(e.key),
          )).toList(),
        ),
      if (tags.isNotEmpty) const SizedBox(height: 8),
      Row(children: [
        Expanded(child: TextField(
          controller: ctrl,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 13),
          decoration: InputDecoration(
            filled: true,
            fillColor: isDark ? AppColors.darkInset : AppColors.lightInset,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            isDense: true,
            hintText: isAr ? 'إضافة...' : 'Add...',
            hintStyle: TextStyle(color: isDark ? AppColors.darkForegroundFaint : AppColors.lightForegroundFaint, fontSize: 12),
          ),
          onSubmitted: (_) => onAdd(),
        )),
        TextButton(onPressed: onAdd, child: Text(isAr ? 'إضافة' : 'Add', style: const TextStyle(color: AppColors.crimson, fontWeight: FontWeight.w600))),
      ]),
    ]);
  }

  // ── Row builders ──────────────────────────────────────────────────────────────

  Widget _medicationRow(int i, MedicationModel m, bool isDark, bool isAr) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Expanded(child: _inline(isAr ? 'الدواء' : 'Name', m.name, isDark, (v) => setState(() => _medications[i] = MedicationModel(name: v, dosage: m.dosage, frequency: m.frequency)))),
        const SizedBox(width: 6),
        Expanded(child: _inline(isAr ? 'الجرعة' : 'Dosage', m.dosage, isDark, (v) => setState(() => _medications[i] = MedicationModel(name: m.name, dosage: v, frequency: m.frequency)))),
        const SizedBox(width: 6),
        Expanded(child: _inline(isAr ? 'التكرار' : 'Freq.', m.frequency, isDark, (v) => setState(() => _medications[i] = MedicationModel(name: m.name, dosage: m.dosage, frequency: v)))),
        IconButton(onPressed: () => setState(() => _medications.removeAt(i)), icon: const Icon(Icons.close, size: 16, color: AppColors.crimson)),
      ]),
    );
  }

  Widget _surgeryRow(int i, SurgeryModel s, bool isDark, bool isAr) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Expanded(child: _inline(isAr ? 'الإجراء' : 'Procedure', s.procedure, isDark, (v) => setState(() => _surgicalHistory[i] = SurgeryModel(procedure: v, date: s.date, hospital: s.hospital)))),
        const SizedBox(width: 6),
        Expanded(child: _inline(isAr ? 'التاريخ' : 'Date', s.date, isDark, (v) => setState(() => _surgicalHistory[i] = SurgeryModel(procedure: s.procedure, date: v, hospital: s.hospital)))),
        const SizedBox(width: 6),
        Expanded(child: _inline(isAr ? 'المستشفى' : 'Hospital', s.hospital, isDark, (v) => setState(() => _surgicalHistory[i] = SurgeryModel(procedure: s.procedure, date: s.date, hospital: v)))),
        IconButton(onPressed: () => setState(() => _surgicalHistory.removeAt(i)), icon: const Icon(Icons.close, size: 16, color: AppColors.crimson)),
      ]),
    );
  }

  Widget _familyRow(int i, FamilyHistoryModel f, bool isDark, bool isAr) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Expanded(child: _inline(isAr ? 'الحالة' : 'Condition', f.condition, isDark, (v) => setState(() => _familyHistory[i] = FamilyHistoryModel(condition: v, relation: f.relation)))),
        const SizedBox(width: 6),
        Expanded(child: _inline(isAr ? 'القرابة' : 'Relation', f.relation, isDark, (v) => setState(() => _familyHistory[i] = FamilyHistoryModel(condition: f.condition, relation: v)))),
        IconButton(onPressed: () => setState(() => _familyHistory.removeAt(i)), icon: const Icon(Icons.close, size: 16, color: AppColors.crimson)),
      ]),
    );
  }

  Widget _vaccinationRow(int i, VaccinationModel v, bool isDark, bool isAr) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Expanded(child: _inline(isAr ? 'اللقاح' : 'Vaccine', v.vaccine, isDark, (val) => setState(() => _vaccinations[i] = VaccinationModel(vaccine: val, date: v.date)))),
        const SizedBox(width: 6),
        Expanded(child: _inline(isAr ? 'التاريخ' : 'Date', v.date, isDark, (val) => setState(() => _vaccinations[i] = VaccinationModel(vaccine: v.vaccine, date: val)))),
        IconButton(onPressed: () => setState(() => _vaccinations.removeAt(i)), icon: const Icon(Icons.close, size: 16, color: AppColors.crimson)),
      ]),
    );
  }

  Widget _contactFields(EmergencyContactModel c, bool isDark, bool isAr, void Function(EmergencyContactModel) onChange) {
    return Row(children: [
      Expanded(child: _inline(isAr ? 'الاسم' : 'Name', c.name, isDark, (v) => onChange(EmergencyContactModel(name: v, relation: c.relation, phone: c.phone)))),
      const SizedBox(width: 6),
      Expanded(child: _inline(isAr ? 'القرابة' : 'Relation', c.relation, isDark, (v) => onChange(EmergencyContactModel(name: c.name, relation: v, phone: c.phone)))),
      const SizedBox(width: 6),
      Expanded(child: _inline(isAr ? 'الهاتف' : 'Phone', c.phone, isDark, (v) => onChange(EmergencyContactModel(name: c.name, relation: c.relation, phone: v)))),
    ]);
  }

  // ── Field primitives ──────────────────────────────────────────────────────────

  Widget _inline(String hint, String initial, bool isDark, void Function(String) onChanged) {
    return TextFormField(
      initialValue: initial,
      onChanged: onChanged,
      style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 12),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 11, color: isDark ? AppColors.darkForegroundFaint : AppColors.lightForegroundFaint),
        filled: true,
        fillColor: isDark ? AppColors.darkInset : AppColors.lightInset,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        isDense: true,
      ),
    );
  }

  Widget _textField(String label, TextEditingController ctrl, bool isDark) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted, fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      TextField(
        controller: ctrl,
        style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 13),
        decoration: InputDecoration(
          filled: true,
          fillColor: isDark ? AppColors.darkInset : AppColors.lightInset,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          isDense: true,
        ),
      ),
    ]);
  }

  Widget _numField(String label, String value, bool isDark, void Function(String) onChanged) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 10, color: isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted, fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      TextFormField(
        initialValue: value,
        keyboardType: TextInputType.number,
        onChanged: onChanged,
        style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 13),
        decoration: InputDecoration(
          filled: true,
          fillColor: isDark ? AppColors.darkInset : AppColors.lightInset,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          isDense: true,
        ),
      ),
    ]);
  }

  Widget _readonlyField(String label, String value, bool isDark) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 10, color: isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted, fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkInset : AppColors.lightInset,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(value, style: TextStyle(color: isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted, fontSize: 13, fontWeight: FontWeight.w600)),
      ),
    ]);
  }

  Widget _dropdownField(String label, String value, List<String> options, bool isDark, void Function(String?) onChanged) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 10, color: isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted, fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkInset : AppColors.lightInset,
          borderRadius: BorderRadius.circular(10),
        ),
        child: DropdownButton<String>(
          value: value.isEmpty ? null : value,
          isExpanded: true,
          underline: const SizedBox.shrink(),
          dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 12),
          hint: Text('—', style: TextStyle(color: isDark ? AppColors.darkForegroundFaint : AppColors.lightForegroundFaint, fontSize: 12)),
          items: options.map((o) => DropdownMenuItem(value: o, child: Text(o, style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 12)))).toList(),
          onChanged: onChanged,
        ),
      ),
    ]);
  }

  Widget _addBtn(String label, VoidCallback onTap) => TextButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.add, size: 16, color: AppColors.crimson),
        label: Text(label, style: const TextStyle(color: AppColors.crimson, fontSize: 13, fontWeight: FontWeight.w600)),
      );
}
