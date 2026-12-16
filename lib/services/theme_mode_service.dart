import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_colors.dart';

abstract interface class ThemeModeStore {
  Future<bool> loadDarkMode();

  Future<void> saveDarkMode(bool enabled);
}

class SharedPreferencesThemeModeStore implements ThemeModeStore {
  static const _darkModeKey = 'dark_mode_enabled';

  @override
  Future<bool> loadDarkMode() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_darkModeKey) ?? false;
  }

  @override
  Future<void> saveDarkMode(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_darkModeKey, enabled);
  }
}

class ThemeModeService extends ChangeNotifier {
  ThemeModeService({ThemeModeStore? store})
    : _store = store ?? SharedPreferencesThemeModeStore();

  static final ThemeModeService instance = ThemeModeService();

  final ThemeModeStore _store;
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  Future<void> load() async {
    _isDarkMode = await _store.loadDarkMode();
    AppColors.isDarkMode = _isDarkMode;
    notifyListeners();
  }

  Future<void> setDarkMode(bool enabled) async {
    if (enabled == _isDarkMode) return;

    await _store.saveDarkMode(enabled);
    _isDarkMode = enabled;
    AppColors.isDarkMode = enabled;
    notifyListeners();
  }
}
