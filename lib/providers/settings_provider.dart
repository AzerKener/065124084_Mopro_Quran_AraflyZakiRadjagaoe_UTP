import 'package:flutter/material.dart';

import '../models/app_settings.dart';
import '../services/local_storage_service.dart';

/// Menyimpan dan menerapkan pengaturan tampilan secara langsung.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._storage) : _settings = _storage.loadSettings();

  final LocalStorageService _storage;
  AppSettings _settings;

  AppSettings get settings => _settings;

  Future<void> setArabFontSize(double value) async {
    _settings = _settings.copyWith(arabFontSize: value.clamp(20, 40));
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> setShowLatin(bool value) async {
    _settings = _settings.copyWith(showLatin: value);
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> setShowTranslation(bool value) async {
    _settings = _settings.copyWith(showTranslation: value);
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> setThemeMode(ThemeMode value) async {
    _settings = _settings.copyWith(themeMode: value);
    notifyListeners();
    await _storage.saveSettings(_settings);
  }
}
