import '../services/api_service.dart';
import '../../core/config/api_config.dart';
import '../models/health_model.dart';

class HealthRepository {
  final ApiService _api;

  HealthRepository(this._api);

  Future<HealthModel> getHealth() async {
    final response = await _api.get(ApiConfig.health);
    return HealthModel.fromJson(response.data);
  }

  Future<HealthModel> updateHealth(HealthModel health) async {
    final response = await _api.put(ApiConfig.health, data: health.toJson());
    return HealthModel.fromJson(response.data);
  }
}
