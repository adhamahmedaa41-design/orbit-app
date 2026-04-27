import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/storage_service.dart';
import '../../data/services/api_service.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/repositories/health_repository.dart';
import '../../data/repositories/contact_repository.dart';
import '../../data/repositories/incident_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/sos_repository.dart';
import '../../data/repositories/sensor_repository.dart';
import '../../data/models/user_model.dart';
import 'package:dio/dio.dart';
import 'dart:async';

// Core services
final storageServiceProvider = Provider<StorageService>((ref) => StorageService());

final apiServiceProvider = Provider<ApiService>((ref) {
  final storage = ref.read(storageServiceProvider);
  return ApiService(
    storage: storage,
    onUnauthorized: () {
      ref.read(authProvider.notifier).logout();
    },
  );
});

// Repositories
final authRepoProvider = Provider((ref) => AuthRepository(ref.read(apiServiceProvider)));
final userRepoProvider = Provider((ref) => UserRepository(ref.read(apiServiceProvider)));
final healthRepoProvider = Provider((ref) => HealthRepository(ref.read(apiServiceProvider)));
final contactRepoProvider = Provider((ref) => ContactRepository(ref.read(apiServiceProvider)));
final incidentRepoProvider = Provider((ref) => IncidentRepository(ref.read(apiServiceProvider)));
final settingsRepoProvider = Provider((ref) => SettingsRepository(ref.read(apiServiceProvider)));
final sosRepoProvider = Provider((ref) => SosRepository(ref.read(apiServiceProvider)));
final sensorRepoProvider = Provider((ref) => SensorRepository(ref.read(apiServiceProvider)));

// Auth state
class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;
  final bool isInitialized;

  AuthState({this.user, this.isLoading = false, this.error, this.isInitialized = false});

  bool get isAuthenticated => user != null;
  bool get isGuest => user?.isGuest ?? false;

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    String? error,
    bool? isInitialized,
    bool clearUser = false,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref _ref;

  AuthNotifier(this._ref) : super(AuthState());

  Future<void> init() async {
    state = state.copyWith(isLoading: true);
    try {
      final token = await _ref.read(storageServiceProvider).getToken();
      if (token != null) {
        final user = await _ref.read(authRepoProvider).getCurrentUser();
        state = AuthState(user: user, isInitialized: true);
      } else {
        state = AuthState(isInitialized: true);
      }
    } catch (_) {
      await _ref.read(storageServiceProvider).deleteToken();
      state = AuthState(isInitialized: true);
    }
  }

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String braceletCode,
    String? doctorId,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _ref.read(authRepoProvider).register(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        braceletCode: braceletCode,
        doctorId: doctorId,
      );
      state = state.copyWith(isLoading: false);
      return result;
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ?? 'Registration failed';
      state = state.copyWith(isLoading: false, error: msg);
      throw msg;
    }
  }

  Future<void> verifyOtp({required String email, required String otp}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _ref.read(authRepoProvider).verifyOtp(email: email, otp: otp);
      final token = result['token'];
      await _ref.read(storageServiceProvider).saveToken(token);
      final user = UserModel.fromJson(result['user']);
      state = AuthState(user: user, isInitialized: true);
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ?? 'OTP verification failed';
      state = state.copyWith(isLoading: false, error: msg);
      throw msg;
    }
  }

  Future<Map<String, dynamic>?> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _ref.read(authRepoProvider).login(email: email, password: password);
      final token = result['token'];
      await _ref.read(storageServiceProvider).saveToken(token);
      UserModel user;
      try {
        user = await _ref.read(authRepoProvider).getCurrentUser();
      } catch (_) {
        user = UserModel.fromJson((result['user'] ?? {}) as Map<String, dynamic>);
      }
      state = AuthState(user: user, isInitialized: true);
      return null;
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final data = e.response?.data;
      if (statusCode == 403 && data?['isVerified'] == false) {
        state = state.copyWith(isLoading: false);
        return {'needsVerification': true, 'email': data?['email'] ?? email};
      }
      final msg = data?['message'] ?? 'Login failed';
      state = state.copyWith(isLoading: false, error: msg);
      throw msg;
    }
  }

  /// Dedicated doctor login — uses the doctor-specific endpoint.
  Future<Map<String, dynamic>?> doctorLogin({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _ref.read(authRepoProvider).doctorLogin(
        email: email,
        password: password,
      );
      final token = result['token'];
      await _ref.read(storageServiceProvider).saveToken(token);
      UserModel user;
      try {
        user = await _ref.read(authRepoProvider).getCurrentUser();
      } catch (_) {
        user = UserModel.fromJson((result['user'] ?? {}) as Map<String, dynamic>);
      }
      state = AuthState(user: user, isInitialized: true);
      return null;
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final data = e.response?.data;
      if (statusCode == 403 && data?['isVerified'] == false) {
        state = state.copyWith(isLoading: false);
        return {'needsVerification': true, 'email': data?['email'] ?? email};
      }
      final msg = data?['message'] ?? data?['error'] ?? 'Doctor login failed';
      state = state.copyWith(isLoading: false, error: msg);
      throw msg;
    }
  }

  Future<void> guestLogin({required String braceletCode}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _ref.read(authRepoProvider).guestLogin(braceletCode: braceletCode);
      final token = result['token'];
      await _ref.read(storageServiceProvider).saveToken(token);
      final user = UserModel.fromJson(result['user']);
      state = AuthState(user: user, isInitialized: true);
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ?? 'Guest login failed';
      state = state.copyWith(isLoading: false, error: msg);
      throw msg;
    }
  }

  Future<void> logout() async {
    await _ref.read(storageServiceProvider).deleteToken();
    state = AuthState(isInitialized: true);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void setError(String message) {
    state = state.copyWith(error: message);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});
