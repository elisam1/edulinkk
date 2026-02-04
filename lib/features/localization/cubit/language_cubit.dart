import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Supported languages in EduLink
enum AppLanguage {
  english,
  french,
  akan,
}

/// Language state
class LanguageState {
  final AppLanguage language;
  final Locale locale;

  const LanguageState({
    required this.language,
    required this.locale,
  });

  LanguageState copyWith({
    AppLanguage? language,
    Locale? locale,
  }) {
    return LanguageState(
      language: language ?? this.language,
      locale: locale ?? this.locale,
    );
  }
}

/// Language Cubit for managing app language
class LanguageCubit extends Cubit<LanguageState> {
  static const String _languageKey = 'app_language';

  LanguageCubit()
      : super(const LanguageState(
          language: AppLanguage.english,
          locale: Locale('en'),
        )) {
    _loadLanguage();
  }

  /// Load saved language preference
  Future<void> _loadLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLanguage = prefs.getString(_languageKey);

      if (savedLanguage != null) {
        final language = AppLanguage.values.firstWhere(
          (e) => e.name == savedLanguage,
          orElse: () => AppLanguage.english,
        );
        _updateLanguage(language);
      }
    } catch (e) {
      debugPrint('Error loading language: $e');
    }
  }

  /// Set language
  Future<void> setLanguage(AppLanguage language) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languageKey, language.name);
      _updateLanguage(language);
    } catch (e) {
      debugPrint('Error saving language: $e');
      _updateLanguage(language);
    }
  }

  void _updateLanguage(AppLanguage language) {
    final locale = switch (language) {
      AppLanguage.english => const Locale('en'),
      AppLanguage.french => const Locale('fr'),
      AppLanguage.akan => const Locale('ak'),
    };

    emit(LanguageState(
      language: language,
      locale: locale,
    ));
  }

  /// Get display name for language
  String getLanguageDisplayName(AppLanguage language) {
    switch (language) {
      case AppLanguage.english:
        return 'English';
      case AppLanguage.french:
        return 'Français';
      case AppLanguage.akan:
        return 'Akan (Twi)';
    }
  }

  /// Get current language display name
  String get currentLanguageDisplayName =>
      getLanguageDisplayName(state.language);
}
