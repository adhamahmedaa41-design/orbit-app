import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../data/models/incident_model.dart';
import 'auth_provider.dart';

class IncidentState {
  final List<IncidentModel> incidents;
  final bool isLoading;
  final String? error;

  IncidentState({this.incidents = const [], this.isLoading = false, this.error});

  IncidentState copyWith({
    List<IncidentModel>? incidents,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return IncidentState(
      incidents: incidents ?? this.incidents,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class IncidentNotifier extends StateNotifier<IncidentState> {
  final Ref _ref;

  IncidentNotifier(this._ref) : super(IncidentState());

  Future<void> fetch() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final incidents = await _ref.read(incidentRepoProvider).getIncidents();
      state = IncidentState(incidents: incidents);
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data?['error'] ?? 'Failed to load incidents',
      );
    }
  }

  Future<void> create(IncidentModel incident) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final created = await _ref.read(incidentRepoProvider).createIncident(incident);
      state = IncidentState(incidents: [created, ...state.incidents]);
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data?['error'] ?? 'Failed to report incident',
      );
      rethrow;
    }
  }

  Future<void> update(String id, IncidentModel incident) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final updated = await _ref.read(incidentRepoProvider).updateIncident(id, incident);
      state = IncidentState(
        incidents: state.incidents.map((i) => i.id == id ? updated : i).toList(),
      );
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data?['error'] ?? 'Failed to update incident',
      );
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _ref.read(incidentRepoProvider).deleteIncident(id);
      state = IncidentState(
        incidents: state.incidents.where((i) => i.id != id).toList(),
      );
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data?['error'] ?? 'Failed to delete incident',
      );
    }
  }
}

final incidentProvider = StateNotifierProvider<IncidentNotifier, IncidentState>((ref) {
  return IncidentNotifier(ref);
});
