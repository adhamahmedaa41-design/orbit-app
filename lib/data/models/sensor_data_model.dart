/// Model matching the backend SensorData Mongoose document.
class SensorData {
  final String? id;
  final int heartRate;
  final int batteryLevel;
  final int signalStrength;
  final double longitude;
  final double latitude;
  final bool emergency;
  final DateTime timestamp;

  SensorData({
    this.id,
    this.heartRate = 0,
    this.batteryLevel = 0,
    this.signalStrength = 0,
    this.longitude = 0,
    this.latitude = 0,
    this.emergency = false,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory SensorData.fromJson(Map<String, dynamic> json) => SensorData(
        id: json['_id'] as String?,
        heartRate: (json['heartRate'] as num?)?.toInt() ?? 0,
        batteryLevel: (json['batteryLevel'] as num?)?.toInt() ?? 0,
        signalStrength: (json['signalStrength'] as num?)?.toInt() ?? 0,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
        latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
        emergency: json['emergency'] == true,
        timestamp: json['timestamp'] != null
            ? DateTime.parse(json['timestamp'] as String)
            : DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'heartRate': heartRate,
        'batteryLevel': batteryLevel,
        'signalStrength': signalStrength,
        'longitude': longitude,
        'latitude': latitude,
        'emergency': emergency,
        'timestamp': timestamp.toIso8601String(),
      };
}
