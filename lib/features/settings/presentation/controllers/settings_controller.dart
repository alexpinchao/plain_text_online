import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState {
  final ThemeMode themeMode;
  final Locale? locale;

  SettingsState({
    this.themeMode = ThemeMode.system,
    this.locale,
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    Locale? locale,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
    );
  }
}

class SettingsController extends StateNotifier<SettingsState> {
  static const String _themeKey = 'theme_mode';
  static const String _langKey = 'language_code';
  
  SharedPreferences? _prefs;

  SettingsController() : super(SettingsState()) {
    _init();
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
    final themeIndex = _prefs?.getInt(_themeKey) ?? ThemeMode.system.index;
    final langCode = _prefs?.getString(_langKey);
    
    state = state.copyWith(
      themeMode: ThemeMode.values[themeIndex],
      locale: langCode != null ? Locale(langCode) : null,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _prefs?.setInt(_themeKey, mode.index);
  }

  Future<void> setLocale(Locale locale) async {
    state = state.copyWith(locale: locale);
    await _prefs?.setString(_langKey, locale.languageCode);
  }
}

final settingsControllerProvider = StateNotifierProvider<SettingsController, SettingsState>((ref) {
  return SettingsController();
});
