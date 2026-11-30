import 'package:flutter/material.dart';

import '../utils/json_helpers.dart';

/// Pengaturan tampilan yang disimpan di SharedPreferences.
class AppSettings {
  const AppSettings({
    this.arabFontSize = 28,
    this.showLatin = true,
    this.showTranslation = true,
    this.themeMode = ThemeMode.system,
  });

  final double arabFontSize;
  final bool showLatin;
  final bool showTranslation;
  final ThemeMode themeMode;

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      arabFontSize: readDouble(json['arabFontSize'], fallback: 28)
          .clamp(20, 40)
          .toDouble(),
      showLatin: readBool(json['showLatin'], fallback: true),
      showTranslation: readBool(json['showTranslation'], fallback: true),
      themeMode: _themeModeFromString(readString(json['themeMode'])),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'arabFontSize': arabFontSize,
      'showLatin': showLatin,
      'showTranslation': showTranslation,
      'themeMode': themeMode.name,
    };
  }

  AppSettings copyWith({
    double? arabFontSize,
    bool? showLatin,
    bool? showTranslation,
    ThemeMode? themeMode,
  }) {
    return AppSettings(
      arabFontSize: arabFontSize ?? this.arabFontSize,
      showLatin: showLatin ?? this.showLatin,
      showTranslation: showTranslation ?? this.showTranslation,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  static ThemeMode _themeModeFromString(String value) {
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
