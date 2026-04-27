import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/sensor_data_model.dart';
import '../../data/models/settings_model.dart';
import '../../main.dart';
import 'auth_provider.dart';
import 'settings_provider.dart';

/// Duration between API polls (matching web: 5 seconds).
const _pollIntervalSeconds = 5;

/// If the latest sensor reading is older than this, device is "offline".
const _offlineThresholdMs = 30000; // 30 seconds

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

class HealthMetrics {
  final int heartRate;
  final double battery;
  final int signalStrength;
  final String deviceStatus; // 'online' | 'offline'
  final double latitude;
  final double longitude;
  final bool emergency;
  final DateTime? timestamp;
  final bool waitingForData;
  final String? activeAlert; // latest alert message (null = no active alert)

  HealthMetrics({
    this.heartRate = 0,
    this.battery = 0,
    this.signalStrength = 0,
    this.deviceStatus = 'offline',
    this.latitude = 0,
    this.longitude = 0,
    this.emergency = false,
    this.timestamp,
    this.waitingForData = true,
    this.activeAlert,
  });

  /// Heart rate status label using configurable thresholds.
  String heartRateStatusWith(SettingsSafety? safety) {
    if (waitingForData || heartRate == 0) return '—';
    final low = safety?.heartRateLowThreshold ?? 50;
    final high = safety?.heartRateHighThreshold ?? 120;
    if (heartRate < low) return 'Low';
    if (heartRate > high) return 'Elevated';
    if (heartRate > 100) return 'High Normal';
    return 'Normal';
  }

  /// Convenience getter using default thresholds (used when settings not yet loaded).
  String get heartRateStatus => heartRateStatusWith(null);

  HealthMetrics copyWith({
    int? heartRate,
    double? battery,
    int? signalStrength,
    String? deviceStatus,
    double? latitude,
    double? longitude,
    bool? emergency,
    DateTime? timestamp,
    bool? waitingForData,
    String? activeAlert,
    bool clearAlert = false,
  }) {
    return HealthMetrics(
      heartRate: heartRate ?? this.heartRate,
      battery: battery ?? this.battery,
      signalStrength: signalStrength ?? this.signalStrength,
      deviceStatus: deviceStatus ?? this.deviceStatus,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      emergency: emergency ?? this.emergency,
      timestamp: timestamp ?? this.timestamp,
      waitingForData: waitingForData ?? this.waitingForData,
      activeAlert: clearAlert ? null : (activeAlert ?? this.activeAlert),
    );
  }
}

// ---------------------------------------------------------------------------
// Notifier — polls /api/sensor/latest and checks safety limits
// ---------------------------------------------------------------------------

class HealthMetricsNotifier extends StateNotifier<HealthMetrics> {
  final Ref _ref;
  Timer? _timer;
  String _lastAlertKey = '';
  bool _highHrEmailSent = false;
  bool _lowHrEmailSent = false;
  bool _locationEmailSent = false;

  /// Optional callback so the dashboard can show SnackBars.
  void Function(String message, {bool isEmergency})? onAlert;

  HealthMetricsNotifier(this._ref) : super(HealthMetrics()) {
    _startPolling();
  }

  // ---- polling ----

  void _startPolling() {
    // Initial fetch
    _fetchLatest();

    // Periodic poll
    _timer = Timer.periodic(
      const Duration(seconds: _pollIntervalSeconds),
      (_) => _fetchLatest(),
    );
  }

  Future<void> _fetchLatest() async {
    try {
      final sensor = await _ref.read(sensorRepoProvider).getLatest();

      if (sensor == null) {
        state = state.copyWith(waitingForData: true, deviceStatus: 'offline');
        return;
      }

      // Determine device status from data freshness
      final dataAgeMs =
          DateTime.now().difference(sensor.timestamp).inMilliseconds;
      final status = dataAgeMs < _offlineThresholdMs ? 'online' : 'offline';

      state = state.copyWith(
        heartRate: sensor.heartRate,
        battery: sensor.batteryLevel.toDouble(),
        signalStrength: sensor.signalStrength,
        latitude: sensor.latitude,
        longitude: sensor.longitude,
        emergency: sensor.emergency,
        timestamp: sensor.timestamp,
        deviceStatus: status,
        waitingForData: false,
      );

      // Check safety limits
      _checkAlerts(sensor);
    } catch (_) {
      // Silently fail on polling — do not toast on every failed request
      state = state.copyWith(deviceStatus: 'offline');
    }
  }

  /// Refresh data on demand (e.g. pull-to-refresh).
  Future<void> refresh() => _fetchLatest();

  // ---- alert checking (mirrors DashboardPage.tsx checkLimits) ----

  void _checkAlerts(SensorData data) {
    final settingsState = _ref.read(settingsProvider);
    final safety = settingsState.settings?.safety;
    final lang = _ref.read(languageProvider).languageCode;
    final isAr = lang == 'ar';

    // If settings haven't loaded yet, use defaults
    final highHr = safety?.heartRateHighThreshold ?? 120;
    final lowHr = safety?.heartRateLowThreshold ?? 50;
    final minLat = safety?.minLatitude ?? 30.0;
    final maxLat = safety?.maxLatitude ?? 31.0;
    final minLng = safety?.minLongitude ?? 31.0;
    final maxLng = safety?.maxLongitude ?? 32.0;

    // Emergency flag from hardware
    if (data.emergency) {
      if (_lastAlertKey != 'emergency') {
        _lastAlertKey = 'emergency';
        final msg = isAr
            ? '🚨 تم استقبال إشارة طوارئ من السوار!'
            : '🚨 EMERGENCY signal received from bracelet!';
        state = state.copyWith(activeAlert: msg);
        onAlert?.call(msg, isEmergency: true);
      }
      return;
    }

    final alerts = <String>[];
    final sosRepo = _ref.read(sosRepoProvider);

    // Heart rate checks
    final isLow = data.heartRate > 0 && data.heartRate < lowHr;
    final isHigh = data.heartRate > highHr;

    if (isLow) {
      alerts.add(isAr
          ? '⚠️ النبض منخفض جداً: ${data.heartRate} نبضة/دقيقة (الحد الأدنى: $lowHr)'
          : '⚠️ Pulse TOO LOW: ${data.heartRate} BPM (Min: $lowHr)');
      if (!_lowHrEmailSent) {
        _lowHrEmailSent = true;
        sosRepo.sendHeartRateAlert('low').catchError((_) {});
      }
    } else {
      _lowHrEmailSent = false;
    }

    if (isHigh) {
      alerts.add(isAr
          ? '⚠️ النبض مرتفع جداً: ${data.heartRate} نبضة/دقيقة (الحد الأقصى: $highHr)'
          : '⚠️ Pulse TOO HIGH: ${data.heartRate} BPM (Max: $highHr)');
      if (!_highHrEmailSent) {
        _highHrEmailSent = true;
        sosRepo.sendHeartRateAlert('high').catchError((_) {});
      }
    } else {
      _highHrEmailSent = false;
    }

    // Location bounds checks
    final lat = data.latitude;
    final lng = data.longitude;
    final outOfBounds =
        lat < minLat || lat > maxLat || lng < minLng || lng > maxLng;
    if (outOfBounds) {
      alerts.add(isAr
          ? '⚠️ الموقع خارج الحدود!\nخط العرض: ${lat.toStringAsFixed(6)}, خط الطول: ${lng.toStringAsFixed(6)}'
          : '⚠️ LOCATION OUT OF BOUNDS!\nLat: ${lat.toStringAsFixed(6)}, Lng: ${lng.toStringAsFixed(6)}');
      if (!_locationEmailSent) {
        _locationEmailSent = true;
        sosRepo
            .sendLocationAlert(latitude: lat, longitude: lng)
            .catchError((_) {});
      }
    } else {
      _locationEmailSent = false;
    }

    if (alerts.isNotEmpty) {
      final alertKey = alerts.join('|');
      if (_lastAlertKey != alertKey) {
        _lastAlertKey = alertKey;
        final joined = alerts.join('\n');
        state = state.copyWith(activeAlert: joined);
        for (final a in alerts) {
          onAlert?.call(a, isEmergency: false);
        }
      }
    } else {
      _lastAlertKey = '';
      state = state.copyWith(clearAlert: true);
    }
  }

  // ---- location helper (used by SOS) ----

  void updateLocation(double lat, double lng) {
    state = state.copyWith(latitude: lat, longitude: lng);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

// ---------------------------------------------------------------------------
// Provider
// ---------------------------------------------------------------------------

final healthMetricsProvider =
    StateNotifierProvider<HealthMetricsNotifier, HealthMetrics>((ref) {
  return HealthMetricsNotifier(ref);
});
