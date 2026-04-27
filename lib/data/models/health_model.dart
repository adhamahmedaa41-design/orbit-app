class MedicationModel {
  final String name;
  final String dosage;
  final String frequency;
  MedicationModel({this.name = '', this.dosage = '', this.frequency = ''});
  factory MedicationModel.fromJson(Map<String, dynamic> j) =>
      MedicationModel(name: j['name'] ?? '', dosage: j['dosage'] ?? '', frequency: j['frequency'] ?? '');
  Map<String, dynamic> toJson() => {'name': name, 'dosage': dosage, 'frequency': frequency};
}

class SurgeryModel {
  final String procedure;
  final String date;
  final String hospital;
  SurgeryModel({this.procedure = '', this.date = '', this.hospital = ''});
  factory SurgeryModel.fromJson(Map<String, dynamic> j) =>
      SurgeryModel(procedure: j['procedure'] ?? '', date: j['date'] ?? '', hospital: j['hospital'] ?? '');
  Map<String, dynamic> toJson() => {'procedure': procedure, 'date': date, 'hospital': hospital};
}

class FamilyHistoryModel {
  final String condition;
  final String relation;
  FamilyHistoryModel({this.condition = '', this.relation = ''});
  factory FamilyHistoryModel.fromJson(Map<String, dynamic> j) =>
      FamilyHistoryModel(condition: j['condition'] ?? '', relation: j['relation'] ?? '');
  Map<String, dynamic> toJson() => {'condition': condition, 'relation': relation};
}

class VaccinationModel {
  final String vaccine;
  final String date;
  VaccinationModel({this.vaccine = '', this.date = ''});
  factory VaccinationModel.fromJson(Map<String, dynamic> j) =>
      VaccinationModel(vaccine: j['vaccine'] ?? '', date: j['date'] ?? '');
  Map<String, dynamic> toJson() => {'vaccine': vaccine, 'date': date};
}

class EmergencyContactModel {
  final String name;
  final String relation;
  final String phone;
  EmergencyContactModel({this.name = '', this.relation = '', this.phone = ''});
  factory EmergencyContactModel.fromJson(Map<String, dynamic>? j) {
    if (j == null) return EmergencyContactModel();
    return EmergencyContactModel(name: j['name'] ?? '', relation: j['relation'] ?? '', phone: j['phone'] ?? '');
  }
  Map<String, dynamic> toJson() => {'name': name, 'relation': relation, 'phone': phone};
}

class HealthModel {
  final String? id;
  final String userId;
  final String bloodType;
  final double height;
  final double weight;
  final double bmi;
  final List<String> allergies;
  final List<String> chronicDiseases;
  final List<MedicationModel> medications;
  final List<SurgeryModel> surgicalHistory;
  final List<FamilyHistoryModel> familyMedicalHistory;
  final String disability;
  final String smokingStatus;
  final String alcoholStatus;
  final String insuranceProvider;
  final String insuranceId;
  final String policyNumber;
  final EmergencyContactModel primaryEmergencyContact;
  final EmergencyContactModel secondaryEmergencyContact;
  final String lastCheckupDate;
  final List<VaccinationModel> vaccinationRecords;
  final String emergencyNotes;

  HealthModel({
    this.id,
    this.userId = '',
    this.bloodType = '',
    this.height = 0,
    this.weight = 0,
    this.bmi = 0,
    this.allergies = const [],
    this.chronicDiseases = const [],
    this.medications = const [],
    this.surgicalHistory = const [],
    this.familyMedicalHistory = const [],
    this.disability = '',
    this.smokingStatus = 'Non-smoker',
    this.alcoholStatus = 'None',
    this.insuranceProvider = '',
    this.insuranceId = '',
    this.policyNumber = '',
    EmergencyContactModel? primaryEmergencyContact,
    EmergencyContactModel? secondaryEmergencyContact,
    this.lastCheckupDate = '',
    this.vaccinationRecords = const [],
    this.emergencyNotes = '',
  })  : primaryEmergencyContact = primaryEmergencyContact ?? EmergencyContactModel(),
        secondaryEmergencyContact = secondaryEmergencyContact ?? EmergencyContactModel();

  factory HealthModel.fromJson(Map<String, dynamic> json) {
    return HealthModel(
      id: json['_id'] ?? json['id'],
      userId: json['userId'] ?? '',
      bloodType: json['bloodType'] ?? '',
      height: (json['height'] ?? 0).toDouble(),
      weight: (json['weight'] ?? 0).toDouble(),
      bmi: (json['bmi'] ?? 0).toDouble(),
      allergies: List<String>.from(json['allergies'] ?? []),
      chronicDiseases: List<String>.from(json['chronicDiseases'] ?? []),
      medications: (json['medications'] as List? ?? [])
          .map((m) => MedicationModel.fromJson(m as Map<String, dynamic>))
          .toList(),
      surgicalHistory: (json['surgicalHistory'] as List? ?? [])
          .map((s) => SurgeryModel.fromJson(s as Map<String, dynamic>))
          .toList(),
      familyMedicalHistory: (json['familyMedicalHistory'] as List? ?? [])
          .map((f) => FamilyHistoryModel.fromJson(f as Map<String, dynamic>))
          .toList(),
      disability: json['disability'] ?? '',
      smokingStatus: json['smokingStatus'] ?? 'Non-smoker',
      alcoholStatus: json['alcoholStatus'] ?? 'None',
      insuranceProvider: json['insuranceProvider'] ?? '',
      insuranceId: json['insuranceId'] ?? '',
      policyNumber: json['policyNumber'] ?? '',
      primaryEmergencyContact: EmergencyContactModel.fromJson(
          json['primaryEmergencyContact'] as Map<String, dynamic>?),
      secondaryEmergencyContact: EmergencyContactModel.fromJson(
          json['secondaryEmergencyContact'] as Map<String, dynamic>?),
      lastCheckupDate: json['lastCheckupDate'] ?? '',
      vaccinationRecords: (json['vaccinationRecords'] as List? ?? [])
          .map((v) => VaccinationModel.fromJson(v as Map<String, dynamic>))
          .toList(),
      emergencyNotes: json['emergencyNotes'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'bloodType': bloodType,
        'height': height,
        'weight': weight,
        'bmi': bmi,
        'allergies': allergies,
        'chronicDiseases': chronicDiseases,
        'medications': medications.map((m) => m.toJson()).toList(),
        'surgicalHistory': surgicalHistory.map((s) => s.toJson()).toList(),
        'familyMedicalHistory': familyMedicalHistory.map((f) => f.toJson()).toList(),
        'disability': disability,
        'smokingStatus': smokingStatus,
        'alcoholStatus': alcoholStatus,
        'insuranceProvider': insuranceProvider,
        'insuranceId': insuranceId,
        'policyNumber': policyNumber,
        'primaryEmergencyContact': primaryEmergencyContact.toJson(),
        'secondaryEmergencyContact': secondaryEmergencyContact.toJson(),
        'lastCheckupDate': lastCheckupDate,
        'vaccinationRecords': vaccinationRecords.map((v) => v.toJson()).toList(),
        'emergencyNotes': emergencyNotes,
      };
}
