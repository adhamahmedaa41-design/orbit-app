import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../data/models/settings_model.dart';
import 'auth_provider.dart';

class SettingsState {
  final SettingsModel? settings;
  final bool isLoading;
  final String? error;

  SettingsState({this.settings, this.isLoading = false, this.error});

  SettingsState copyWith({
    SettingsModel? settings,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final Ref _ref;

  SettingsNotifier(this._ref) : super(SettingsState());

  Future<void> fetch() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final settings = await _ref.read(settingsRepoProvider).getSettings();
      state = SettingsState(settings: settings);
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data?['error'] ?? 'Failed to load settings',
      );
    }
  }

  Future<void> update(SettingsModel settings) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final updated = await _ref.read(settingsRepoProvider).updateSettings(settings);
      state = SettingsState(settings: updated);
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data?['error'] ?? 'Failed to update settings',
      );
      rethrow;
    }
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier(ref);
});
