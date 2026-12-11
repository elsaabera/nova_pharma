import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_colors.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  static const String _boxName = 'settings';
  static const String _keyThemeMode = 'app_theme_mode';

  ThemeCubit() : super(_getInitialThemeMode()) {
    _applyThemeMode(state);
  }

  static ThemeMode _getInitialThemeMode() {
    try {
      if (Hive.isBoxOpen(_boxName)) {
        final box = Hive.box(_boxName);
        final saved = box.get(_keyThemeMode, defaultValue: 'light') as String?;
        if (saved == 'dark') return ThemeMode.dark;
        if (saved == 'system') return ThemeMode.system;
        return ThemeMode.light;
      }
    } catch (_) {}
    return ThemeMode.light;
  }

  bool get isDarkMode => AppColors.isDarkMode;

  void setThemeMode(ThemeMode mode) {
    // Apply theme mode BEFORE emitting to ensure colors update immediately
    _applyThemeMode(mode);

    // Save to persistent storage
    try {
      if (Hive.isBoxOpen(_boxName)) {
        final box = Hive.box(_boxName);
        final value = mode == ThemeMode.dark
            ? 'dark'
            : (mode == ThemeMode.system ? 'system' : 'light');
        box.put(_keyThemeMode, value);
      }
    } catch (_) {}

    // Emit AFTER applying to trigger rebuild with updated colors
    emit(mode);
  }

  void toggleTheme() {
    final newMode = state == ThemeMode.dark || AppColors.isDarkMode
        ? ThemeMode.light
        : ThemeMode.dark;
    setThemeMode(newMode);
  }

  void _applyThemeMode(ThemeMode mode) {
    if (mode == ThemeMode.dark) {
      AppColors.isDarkMode = true;
    } else if (mode == ThemeMode.light) {
      AppColors.isDarkMode = false;
    } else {
      // System mode: get current platform brightness
      final brightness =
          WidgetsBinding.instance.platformDispatcher.platformBrightness;
      AppColors.isDarkMode = brightness == Brightness.dark;
    }
  }
}
