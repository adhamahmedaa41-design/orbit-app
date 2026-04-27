import '../services/api_service.dart';
import '../../core/config/api_config.dart';
import '../models/user_model.dart';

class AuthRepository {
  final ApiService _api;

  AuthRepository(this._api);

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String braceletCode,
    String? doctorId,
  }) async {
    // Generate username from email (part before @)
    final username = email.split('@').first;
    final data = <String, dynamic>{
      'email': email,
      'password': password,
      'firstName': firstName,
      'lastName': lastName,
      'username': username,
      'braceletCode': braceletCode,
    };
    if (doctorId != null && doctorId.isNotEmpty) {
      data['assignedDoctor'] = doctorId;
    }
    final response = await _api.post(ApiConfig.register, data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final response = await _api.post(ApiConfig.verifyOtp, data: {
      'email': email,
      'otp': otp,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _api.post(ApiConfig.login, data: {
      'email': email,
      'password': password,
    });
    return response.data;
  }

  /// Dedicated doctor login — tries the doctor-specific endpoint first,
  /// falls back to the general /api/auth/login if doctor endpoint returns 404.
  Future<Map<String, dynamic>> doctorLogin({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _api.post(ApiConfig.doctorLogin, data: {
        'email': email,
        'password': password,
      });
      return response.data;
    } catch (e) {
      // Fallback: some backend setups don't have a separate doctor endpoint
      final response = await _api.post(ApiConfig.login, data: {
        'email': email,
        'password': password,
      });
      return response.data;
    }
  }

  Future<Map<String, dynamic>> guestLogin({required String braceletCode}) async {
    final response = await _api.post(ApiConfig.guestLogin, data: {
      'braceletCode': braceletCode,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> resendOtp({required String email}) async {
    final response = await _api.post(ApiConfig.resendOtp, data: {'email': email});
    return response.data;
  }

  Future<Map<String, dynamic>> forgotPassword({required String email}) async {
    final response = await _api.post(ApiConfig.forgotPassword, data: {'email': email});
    return response.data;
  }

  Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String password,
  }) async {
    final response = await _api.post(ApiConfig.resetPassword, data: {
      'token': token,
      'newPassword': password,
    });
    return response.data;
  }

  Future<UserModel> getCurrentUser() async {
    final response = await _api.get(ApiConfig.me);
    return UserModel.fromJson(response.data['user']);
  }

  /// Fetch all registered doctors for the registration dropdown.
  Future<List<Map<String, dynamic>>> getDoctors() async {
    try {
      final response = await _api.get(ApiConfig.doctorsList);
      final data = response.data;
      if (data is List) return List<Map<String, dynamic>>.from(data);
      if (data is Map && data['doctors'] != null) {
        return List<Map<String, dynamic>>.from(data['doctors']);
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
