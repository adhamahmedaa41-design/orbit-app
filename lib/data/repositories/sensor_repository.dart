import '../services/api_service.dart';
import '../../core/config/api_config.dart';
import '../models/sensor_data_model.dart';

class SensorRepository {
  final ApiService _api;

  SensorRepository(this._api);

  /// POST /api/sensor -> creates one sensor reading.
  Future<SensorData> ingest({
    required int heartRate,
    required int batteryLevel,
    required double longitude,
    required double latitude,
    int signalStrength = 0,
    bool emergency = false,
    DateTime? timestamp,
  }) async {
    final response = await _api.post(
      ApiConfig.sensorIngest,
      data: {
        'heartRate': heartRate,
        'batteryLevel': batteryLevel,
        'signalStrength': signalStrength,
        'longitude': longitude,
        'latitude': latitude,
        'emergency': emergency,
        if (timestamp != null) 'timestamp': timestamp.toIso8601String(),
      },
    );

    final data = response.data;
    if (data == null || data['data'] == null) {
      throw StateError('Invalid sensor ingest response: missing data payload');
    }

    return SensorData.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// GET /api/sensor/latest → most recent sensor reading (or null).
  Future<SensorData?> getLatest() async {
    final response = await _api.get(ApiConfig.sensorLatest);
    final data = response.data;

    // Backend returns { data: <doc> | null }
    if (data == null || data['data'] == null) return null;
    return SensorData.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// GET /api/sensor/history?limit=N → list of recent readings.
  Future<List<SensorData>> getHistory({int limit = 50}) async {
    final response =
        await _api.get('${ApiConfig.sensorHistory}?limit=$limit');
    final data = response.data;

    if (data == null || data['data'] == null) return [];
    final list = data['data'] as List;
    return list
        .map((e) => SensorData.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
