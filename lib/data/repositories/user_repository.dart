import '../services/api_service.dart';
import '../../core/config/api_config.dart';
import '../models/user_model.dart';

class UserRepository {
  final ApiService _api;

  UserRepository(this._api);

  Future<UserModel> getProfile() async {
    final response = await _api.get(ApiConfig.userProfile);
    return UserModel.fromJson(response.data['user']);
  }

  Future<UserModel> updateProfile({
    String? name,
    String? bio,
    String? profilePic,
  }) async {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (bio != null) data['bio'] = bio;
    if (profilePic != null) data['profilePic'] = profilePic;

    final response = await _api.put(ApiConfig.userProfile, data: data);
    return UserModel.fromJson(response.data['user']);
  }
}
