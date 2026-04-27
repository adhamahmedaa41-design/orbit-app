import '../services/api_service.dart';
import '../../core/config/api_config.dart';
import '../models/settings_model.dart';

class SettingsRepository {
  final ApiService _api;

  SettingsRepository(this._api);

  Future<SettingsModel> getSettings() async {
    final response = await _api.get(ApiConfig.settings);
    return SettingsModel.fromJson(response.data);
  }

  Future<SettingsModel> updateSettings(SettingsModel settings) async {
    final response = await _api.put(ApiConfig.settings, data: settings.toJson());
    return SettingsModel.fromJson(response.data);
  }
}
