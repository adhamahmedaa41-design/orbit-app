import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../data/models/health_model.dart';
import 'auth_provider.dart';

class HealthState {
  final HealthModel? profile;
  final bool isLoading;
  final String? error;

  HealthState({this.profile, this.isLoading = false, this.error});

  HealthState copyWith({
    HealthModel? profile,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return HealthState(
      profile: profile ?? this.profile,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class HealthNotifier extends StateNotifier<HealthState> {
  final Ref _ref;

  HealthNotifier(this._ref) : super(HealthState());

  Future<void> fetch() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final profile = await _ref.read(healthRepoProvider).getHealth();
      state = HealthState(profile: profile);
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data?['error'] ?? 'Failed to load medical profile',
      );
    }
  }

  Future<void> update(HealthModel health) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final updated = await _ref.read(healthRepoProvider).updateHealth(health);
      state = HealthState(profile: updated);
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data?['error'] ?? 'Failed to update medical profile',
      );
      rethrow;
    }
  }
}

final healthProvider = StateNotifierProvider<HealthNotifier, HealthState>((ref) {
  return HealthNotifier(ref);
});
