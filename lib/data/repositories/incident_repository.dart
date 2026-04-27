import '../services/api_service.dart';
import '../../core/config/api_config.dart';
import '../models/incident_model.dart';

class IncidentRepository {
  final ApiService _api;

  IncidentRepository(this._api);

  Future<List<IncidentModel>> getIncidents() async {
    final response = await _api.get(ApiConfig.incidents);
    final list = response.data as List;
    return list.map((e) => IncidentModel.fromJson(e)).toList();
  }

  Future<List<IncidentModel>> getCommunityIncidents() async {
    final response = await _api.get(ApiConfig.communityIncidents);
    final list = response.data as List;
    return list.map((e) => IncidentModel.fromJson(e)).toList();
  }

  Future<IncidentModel> createIncident(IncidentModel incident) async {
    final response = await _api.post(ApiConfig.incidents, data: incident.toJson());
    return IncidentModel.fromJson(response.data);
  }

  Future<IncidentModel> updateIncident(String id, IncidentModel incident) async {
    final response = await _api.put('${ApiConfig.incidents}/$id', data: incident.toJson());
    return IncidentModel.fromJson(response.data);
  }

  Future<void> deleteIncident(String id) async {
    await _api.delete('${ApiConfig.incidents}/$id');
  }
}
