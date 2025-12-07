import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode {
  dark,        // Varsayılan karanlık tema
  amoled,      // Tam siyah AMOLED tema
  light,       // Aydınlık tema
  colorful,    // Renkli tema
  christmas,   // Yılbaşı teması - Modern, minimal, warm
}

enum AppLanguage {
  turkish,
  english,
  german,
}

class SettingsProvider extends ChangeNotifier {
  AppThemeMode _themeMode = AppThemeMode.dark;
  AppLanguage _language = AppLanguage.turkish;
  
  AppThemeMode get themeMode => _themeMode;
  AppLanguage get language => _language;
  
  Locale get locale {
    switch (_language) {
      case AppLanguage.turkish:
        return const Locale('tr');
      case AppLanguage.english:
        return const Locale('en');
      case AppLanguage.german:
        return const Locale('de');
    }
  }
  
  SettingsProvider() {
    loadSettings();
  }
  
  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    final themeModeIndex = prefs.getInt('theme_mode') ?? 0;
    _themeMode = AppThemeMode.values[themeModeIndex];
    
    final languageIndex = prefs.getInt('language') ?? 0;
    _language = AppLanguage.values[languageIndex];
    
    notifyListeners();
  }
  
  Future<void> setThemeMode(AppThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_mode', mode.index);
    notifyListeners();
  }
  
  Future<void> setLanguage(AppLanguage language) async {
    _language = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('language', language.index);
    notifyListeners();
  }
  
  String getLanguageName(AppLanguage language) {
    switch (language) {
      case AppLanguage.turkish:
        return 'Türkçe';
      case AppLanguage.english:
        return 'English';
      case AppLanguage.german:
        return 'Deutsch';
    }
  }
  
  String getThemeModeName(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.dark:
        return 'Karanlık';
      case AppThemeMode.amoled:
        return 'AMOLED';
      case AppThemeMode.light:
        return 'Aydınlık';
      case AppThemeMode.colorful:
        return 'Renkli';
      case AppThemeMode.christmas:
        return '🎄 Yılbaşı';
    }
  }
  
  IconData getThemeModeIcon(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.dark:
        return Icons.dark_mode;
      case AppThemeMode.amoled:
        return Icons.brightness_2;
      case AppThemeMode.light:
        return Icons.light_mode;
      case AppThemeMode.colorful:
        return Icons.palette;
      case AppThemeMode.christmas:
        return Icons.celebration;
    }
  }
  
  IconData getLanguageIcon(AppLanguage language) {
    switch (language) {
      case AppLanguage.turkish:
        return Icons.flag;
      case AppLanguage.english:
        return Icons.flag_outlined;
      case AppLanguage.german:
        return Icons.flag_circle;
    }
  }
}
