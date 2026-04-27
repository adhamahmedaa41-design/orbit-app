class IncidentModel {
  final String? id;
  final String userId;
  final String type;
  final String severity;
  final String description;
  final double latitude;
  final double longitude;
  final List<String> witnesses;
  final bool communityShared;
  final DateTime? timestamp;

  IncidentModel({
    this.id,
    this.userId = '',
    required this.type,
    required this.severity,
    required this.description,
    this.latitude = 0,
    this.longitude = 0,
    this.witnesses = const [],
    this.communityShared = false,
    this.timestamp,
  });

  factory IncidentModel.fromJson(Map<String, dynamic> json) {
    final loc = json['location'] ?? {};
    return IncidentModel(
      id: json['_id'] ?? json['id'],
      userId: json['userId'] ?? '',
      type: json['type'] ?? '',
      severity: json['severity'] ?? '',
      description: json['description'] ?? '',
      latitude: (loc['latitude'] ?? 0).toDouble(),
      longitude: (loc['longitude'] ?? 0).toDouble(),
      witnesses: List<String>.from(json['witnesses'] ?? []),
      communityShared: json['communityShared'] ?? false,
      timestamp: json['timestamp'] != null ? DateTime.tryParse(json['timestamp']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        'severity': severity,
        'description': description,
        'location': {'latitude': latitude, 'longitude': longitude},
        'witnesses': witnesses,
        'communityShared': communityShared,
      };
}
