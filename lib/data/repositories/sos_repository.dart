import '../services/api_service.dart';
import '../../core/config/api_config.dart';
import '../models/emergency_event_model.dart';

class SosRepository {
  final ApiService _api;

  SosRepository(this._api);

  Future<EmergencyEventModel> triggerSos({
    required double latitude,
    required double longitude,
    required int heartRate,
    String language = 'en',
  }) async {
    final response = await _api.post(ApiConfig.sosTrigger, data: {
      'location': {'latitude': latitude, 'longitude': longitude},
      'heartRate': heartRate,
      'language': language,
    });
    return EmergencyEventModel.fromJson(response.data);
  }

  Future<List<EmergencyEventModel>> getEvents() async {
    final response = await _api.get(ApiConfig.sosEvents);
    final list = response.data as List;
    return list.map((e) => EmergencyEventModel.fromJson(e)).toList();
  }

  Future<EmergencyEventModel> acknowledge(String id) async {
    final response = await _api.post(ApiConfig.sosAcknowledge(id));
    return EmergencyEventModel.fromJson(response.data);
  }

  Future<EmergencyEventModel> resolve(String id, {String notes = ''}) async {
    final response = await _api.post(ApiConfig.sosResolve(id), data: {'notes': notes});
    return EmergencyEventModel.fromJson(response.data);
  }

  Future<void> sendHeartRateAlert(String alertType) async {
    await _api.post(ApiConfig.sosHeartRateAlert, data: {'alertType': alertType});
  }

  Future<void> sendLocationAlert({
    required double latitude,
    required double longitude,
  }) async {
    await _api.post(
      ApiConfig.sosLocationAlert,
      data: {'latitude': latitude, 'longitude': longitude},
    );
  }

  Future<Map<String, dynamic>> getPublicPatientInfo(String braceletCode) async {
    final response = await _api.get(ApiConfig.sosPublic(braceletCode));
    return response.data;
  }
}
