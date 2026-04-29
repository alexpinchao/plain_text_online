import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState {
  final ThemeMode themeMode;
  final Locale? locale;
  final bool isInitialized;

  SettingsState({
    this.themeMode = ThemeMode.system,
    this.locale,
    this.isInitialized = false,
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    bool? isInitialized,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }
}

class SettingsController extends StateNotifier<SettingsState> {
  static const String _themeKey = 'theme_mode';
  static const String _langKey = 'language_code';

  SettingsController() : super(SettingsState()) {
    _init();
  }

  Future<void> _init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeIndex = prefs.getInt(_themeKey) ?? ThemeMode.system.index;
      final langCode = prefs.getString(_langKey);

      state = state.copyWith(
        themeMode: ThemeMode.values[themeIndex],
        locale: langCode != null ? Locale(langCode) : null,
        isInitialized: true,
      );
    } catch (e) {
      state = state.copyWith(isInitialized: true);
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_themeKey, mode.index);
    } catch (e) {
      // Log error, state already optimistically updated
    }
  }

  Future<void> setLocale(Locale locale) async {
    state = state.copyWith(locale: locale);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_langKey, locale.languageCode);
    } catch (e) {
      // Log error, state already optimistically updated
    }
  }
}

final settingsControllerProvider =
    StateNotifierProvider<SettingsController, SettingsState>((ref) {
  return SettingsController();
});