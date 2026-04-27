import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../data/models/contact_model.dart';
import 'auth_provider.dart';

class ContactState {
  final List<ContactModel> contacts;
  final bool isLoading;
  final String? error;

  ContactState({this.contacts = const [], this.isLoading = false, this.error});

  ContactState copyWith({
    List<ContactModel>? contacts,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return ContactState(
      contacts: contacts ?? this.contacts,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ContactNotifier extends StateNotifier<ContactState> {
  final Ref _ref;

  ContactNotifier(this._ref) : super(ContactState());

  Future<void> fetch() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final contacts = await _ref.read(contactRepoProvider).getContacts();
      state = ContactState(contacts: contacts);
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data?['error'] ?? 'Failed to load contacts',
      );
    }
  }

  Future<void> create(ContactModel contact) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final created = await _ref.read(contactRepoProvider).createContact(contact);
      state = ContactState(contacts: [...state.contacts, created]);
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data?['error'] ?? 'Failed to add contact',
      );
      rethrow;
    }
  }

  Future<void> update(String id, ContactModel contact) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final updated = await _ref.read(contactRepoProvider).updateContact(id, contact);
      state = ContactState(
        contacts: state.contacts.map((c) => c.id == id ? updated : c).toList(),
      );
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data?['error'] ?? 'Failed to update contact',
      );
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _ref.read(contactRepoProvider).deleteContact(id);
      state = ContactState(
        contacts: state.contacts.where((c) => c.id != id).toList(),
      );
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data?['error'] ?? 'Failed to delete contact',
      );
    }
  }
}

final contactProvider = StateNotifierProvider<ContactNotifier, ContactState>((ref) {
  return ContactNotifier(ref);
});
