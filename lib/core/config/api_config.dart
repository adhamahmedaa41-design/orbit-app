import 'package:flutter/foundation.dart';

class ApiConfig {
  ApiConfig._();

  // Set with --dart-define=API_BASE_URL=https://your-api.example.com when needed.
  static String get baseUrl => resolveBaseUrl(
        overrideBaseUrl: const String.fromEnvironment('API_BASE_URL'),
      );

  static String resolveBaseUrl({
    required String overrideBaseUrl,
    bool isWeb = kIsWeb,
    TargetPlatform? platform,
  }) {
    final normalizedOverride = overrideBaseUrl.trim();
    if (normalizedOverride.isNotEmpty) {
      return normalizedOverride;
    }

    final effectivePlatform = platform ?? defaultTargetPlatform;

    if (isWeb) {
      return 'http://localhost:5000';
    }

    if (effectivePlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }

    return 'http://localhost:5000';
  }

  // Auth
  static const String register = '/api/auth/register';
  static const String verifyOtp = '/api/auth/verify-otp';
  static const String login = '/api/auth/login';
  static const String guestLogin = '/api/auth/guest-login';
  static const String resendOtp = '/api/auth/resend-otp';
  static const String forgotPassword = '/api/auth/forgot-password';
  static const String resetPassword = '/api/auth/reset-password';
  static const String me = '/api/auth/me';
  static const String doctorLogin = '/api/auth/doctor-login';
  static const String doctorsList = '/api/doctors';

  // User
  static const String userProfile = '/api/users/me';

  // Health
  static const String health = '/api/health';

  // Contacts
  static const String contacts = '/api/contacts';

  // Incidents
  static const String incidents = '/api/incidents';
  static const String communityIncidents = '/api/incidents/community/incidents';

  // Settings
  static const String settings = '/api/settings';

  // SOS
  static const String sosTrigger = '/api/sos/trigger';
  static const String sosHeartRateAlert = '/api/sos/heart-rate-alert';
  static const String sosLocationAlert = '/api/sos/location-alert';
  static const String sosEvents = '/api/sos';
  static String sosAcknowledge(String id) => '/api/sos/$id/acknowledge';
  static String sosResolve(String id) => '/api/sos/$id/resolve';
  static String sosPublic(String braceletCode) => '/api/sos/public/$braceletCode';

  // Sensor
  static const String sensorIngest = '/api/sensor';
  static const String sensorLatest = '/api/sensor/latest';
  static const String sensorHistory = '/api/sensor/history';

  @Deprecated('Use sensorIngest')
  static const String sensorSetPosition = '/api/sensor/set-position';
}
