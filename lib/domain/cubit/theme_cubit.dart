import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit() : super(const ChangeThemeState(ThemeMode.system));

  static const String _key = 'THEME_MODE';

  /// Load the persisted theme preference from SharedPreferences.
  Future<void> getSavedTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_key);
    if (cached != null) {
      emit(ChangeThemeState(_fromString(cached)));
    }
  }

  /// Persist and apply a new [ThemeMode].
  Future<void> changeTheme(ThemeMode themeMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, _toString(themeMode));
    emit(ChangeThemeState(themeMode));
  }

  // ── Serialisation helpers ──────────────────────────────────────────────

  static String _toString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  static ThemeMode _fromString(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
