import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../data/models/emergency_event_model.dart';
import '../../main.dart';
import 'auth_provider.dart';

class SosState {
  final bool emergencyActive;
  final DateTime? emergencyTimestamp;
  final List<EmergencyEventModel> events;
  final bool isLoading;
  final String? error;

  SosState({
    this.emergencyActive = false,
    this.emergencyTimestamp,
    this.events = const [],
    this.isLoading = false,
    this.error,
  });

  SosState copyWith({
    bool? emergencyActive,
    DateTime? emergencyTimestamp,
    List<EmergencyEventModel>? events,
    bool? isLoading,
    String? error,
    bool clearError = false,
    bool clearTimestamp = false,
  }) {
    return SosState(
      emergencyActive: emergencyActive ?? this.emergencyActive,
      emergencyTimestamp: clearTimestamp ? null : (emergencyTimestamp ?? this.emergencyTimestamp),
      events: events ?? this.events,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class SosNotifier extends StateNotifier<SosState> {
  final Ref _ref;

  SosNotifier(this._ref) : super(SosState());

  Future<void> trigger({
    required double latitude,
    required double longitude,
    required int heartRate,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      // Read the current language to send with the SOS request
      final lang = _ref.read(languageProvider).languageCode;

      final event = await _ref.read(sosRepoProvider).triggerSos(
        latitude: latitude,
        longitude: longitude,
        heartRate: heartRate,
        language: lang,
      );
      state = state.copyWith(
        emergencyActive: true,
        emergencyTimestamp: DateTime.now(),
        events: [event, ...state.events],
        isLoading: false,
      );
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data?['error'] ?? 'Failed to trigger SOS',
      );
    }
  }

  Future<void> fetchEvents() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final events = await _ref.read(sosRepoProvider).getEvents();
      final hasActive = events.any((e) => e.status == 'created' || e.status == 'acknowledged');
      state = SosState(
        events: events,
        emergencyActive: hasActive,
        emergencyTimestamp: hasActive ? events.first.triggeredAt : null,
      );
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data?['error'] ?? 'Failed to load events',
      );
    }
  }

  void cancelEmergency() {
    state = state.copyWith(emergencyActive: false, clearTimestamp: true);
  }
}

final sosProvider = StateNotifierProvider<SosNotifier, SosState>((ref) {
  return SosNotifier(ref);
});
