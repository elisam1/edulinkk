import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Theme mode options
enum AppThemeMode {
  light,
  dark,
  system,
}

/// Theme state
class ThemeState {
  final AppThemeMode themeMode;
  final ThemeMode effectiveThemeMode;

  const ThemeState({
    required this.themeMode,
    required this.effectiveThemeMode,
  });

  ThemeState copyWith({
    AppThemeMode? themeMode,
    ThemeMode? effectiveThemeMode,
  }) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      effectiveThemeMode: effectiveThemeMode ?? this.effectiveThemeMode,
    );
  }
}

/// Theme Cubit for managing app theme
class ThemeCubit extends Cubit<ThemeState> {
  static const String _themeKey = 'app_theme_mode';

  ThemeCubit()
      : super(const ThemeState(
          themeMode: AppThemeMode.system,
          effectiveThemeMode: ThemeMode.system,
        )) {
    _loadTheme();
  }

  /// Load saved theme preference
  Future<void> _loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTheme = prefs.getString(_themeKey);

      if (savedTheme != null) {
        final themeMode = AppThemeMode.values.firstWhere(
          (e) => e.name == savedTheme,
          orElse: () => AppThemeMode.system,
        );
        _updateTheme(themeMode);
      }
    } catch (e) {
      debugPrint('Error loading theme: $e');
    }
  }

  /// Set theme mode
  Future<void> setThemeMode(AppThemeMode mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, mode.name);
      _updateTheme(mode);
    } catch (e) {
      debugPrint('Error saving theme: $e');
      _updateTheme(mode);
    }
  }

  void _updateTheme(AppThemeMode mode) {
    final effectiveMode = switch (mode) {
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
      AppThemeMode.system => ThemeMode.system,
    };

    emit(ThemeState(
      themeMode: mode,
      effectiveThemeMode: effectiveMode,
    ));
  }

  /// Toggle between light and dark (ignoring system)
  void toggleTheme() {
    final newMode = state.themeMode == AppThemeMode.dark
        ? AppThemeMode.light
        : AppThemeMode.dark;
    setThemeMode(newMode);
  }

  /// Check if current theme is dark
  bool get isDarkMode => state.themeMode == AppThemeMode.dark;

  /// Get display name for current theme
  String get themeDisplayName => switch (state.themeMode) {
        AppThemeMode.light => 'Light',
        AppThemeMode.dark => 'Dark',
        AppThemeMode.system => 'System Default',
      };
}
