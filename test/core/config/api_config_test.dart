import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_app/core/config/api_config.dart';

void main() {
  group('ApiConfig.resolveBaseUrl', () {
    test('uses explicit override when provided', () {
      final value = ApiConfig.resolveBaseUrl(
        overrideBaseUrl: 'https://api.example.com',
        isWeb: false,
        platform: TargetPlatform.android,
      );

      expect(value, 'https://api.example.com');
    });

    test('uses Android emulator host by default on Android', () {
      final value = ApiConfig.resolveBaseUrl(
        overrideBaseUrl: '',
        isWeb: false,
        platform: TargetPlatform.android,
      );

      expect(value, 'http://10.0.2.2:5000');
    });

    test('uses localhost on web by default', () {
      final value = ApiConfig.resolveBaseUrl(
        overrideBaseUrl: '',
        isWeb: true,
        platform: TargetPlatform.android,
      );

      expect(value, 'http://localhost:5000');
    });
  });
}
