class EmergencyEventModel {
  final String? id;
  final String userId;
  final String status;
  final DateTime? triggeredAt;
  final DateTime? acknowledgedAt;
  final DateTime? resolvedAt;
  final List<String> notificationsSent;
  final double latitude;
  final double longitude;
  final int heartRate;
  final String notes;

  EmergencyEventModel({
    this.id,
    this.userId = '',
    this.status = 'created',
    this.triggeredAt,
    this.acknowledgedAt,
    this.resolvedAt,
    this.notificationsSent = const [],
    this.latitude = 0,
    this.longitude = 0,
    this.heartRate = 0,
    this.notes = '',
  });

  factory EmergencyEventModel.fromJson(Map<String, dynamic> json) {
    final loc = json['location'] ?? {};
    return EmergencyEventModel(
      id: json['_id'] ?? json['id'],
      userId: json['userId'] ?? '',
      status: json['status'] ?? 'created',
      triggeredAt: json['triggeredAt'] != null ? DateTime.tryParse(json['triggeredAt']) : null,
      acknowledgedAt: json['acknowledgedAt'] != null ? DateTime.tryParse(json['acknowledgedAt']) : null,
      resolvedAt: json['resolvedAt'] != null ? DateTime.tryParse(json['resolvedAt']) : null,
      notificationsSent: List<String>.from(json['notificationsSent'] ?? []),
      latitude: (loc['latitude'] ?? 0).toDouble(),
      longitude: (loc['longitude'] ?? 0).toDouble(),
      heartRate: json['heartRate'] ?? 0,
      notes: json['notes'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'location': {'latitude': latitude, 'longitude': longitude},
        'heartRate': heartRate,
      };
}
