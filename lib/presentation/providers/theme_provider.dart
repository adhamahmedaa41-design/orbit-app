import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/storage_service.dart';
import 'auth_provider.dart';

class ThemeNotifier extends StateNotifier<bool> {
  final StorageService _storage;

  ThemeNotifier(this._storage) : super(true);

  Future<void> init() async {
    state = await _storage.getDarkMode();
  }

  Future<void> toggle() async {
    state = !state;
    await _storage.saveDarkMode(state);
  }

  Future<void> setDarkMode(bool isDark) async {
    state = isDark;
    await _storage.saveDarkMode(isDark);
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, bool>((ref) {
  final storage = ref.read(storageServiceProvider);
  return ThemeNotifier(storage);
});
