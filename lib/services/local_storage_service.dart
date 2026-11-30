import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/bookmark.dart';
import '../models/last_read.dart';
import '../models/surah.dart';
import '../utils/json_helpers.dart';

/// Hasil cache daftar surah beserta waktu penyimpanannya.
class CachedSurahList {
  const CachedSurahList({required this.surahs, required this.cachedAt});

  final List<Surah> surahs;
  final DateTime cachedAt;
}

/// Penyimpanan lokal menggunakan SharedPreferences.
/// Data kompleks (list/objek) disimpan sebagai JSON string.
class LocalStorageService {
  LocalStorageService(this._prefs);

  static const String bookmarksKey = 'bookmarks';
  static const String lastReadKey = 'last_read';
  static const String settingsKey = 'settings';
  static const String surahListCacheKey = 'surah_list_cache';

  final SharedPreferences _prefs;

  static Future<LocalStorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs);
  }

  /// Memuat daftar bookmark; mengembalikan list kosong bila data rusak.
  List<Bookmark> loadBookmarks() {
    final raw = _prefs.getString(bookmarksKey);
    if (raw == null || raw.isEmpty) return <Bookmark>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Bookmark>[];
      return decoded
          .whereType<Map>()
          .map((item) => Bookmark.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on FormatException {
      return <Bookmark>[];
    }
  }

  /// Menyimpan seluruh bookmark sebagai JSON string.
  Future<bool> saveBookmarks(List<Bookmark> bookmarks) {
    final raw = jsonEncode(
      bookmarks.map((bookmark) => bookmark.toJson()).toList(),
    );
    return _prefs.setString(bookmarksKey, raw);
  }

  /// Memuat posisi terakhir dibaca.
  LastRead? loadLastRead() {
    final raw = _prefs.getString(lastReadKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return LastRead.fromJson(Map<String, dynamic>.from(decoded));
    } on FormatException {
      return null;
    }
  }

  /// Menyimpan posisi terakhir dibaca.
  Future<bool> saveLastRead(LastRead lastRead) {
    return _prefs.setString(lastReadKey, jsonEncode(lastRead.toJson()));
  }

  /// Memuat pengaturan tampilan dengan nilai default bila belum pernah disimpan.
  AppSettings loadSettings() {
    final raw = _prefs.getString(settingsKey);
    if (raw == null || raw.isEmpty) return const AppSettings();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const AppSettings();
      return AppSettings.fromJson(Map<String, dynamic>.from(decoded));
    } on FormatException {
      return const AppSettings();
    }
  }

  /// Menyimpan pengaturan tampilan.
  Future<bool> saveSettings(AppSettings settings) {
    return _prefs.setString(settingsKey, jsonEncode(settings.toJson()));
  }

  /// Menyimpan cache daftar surah agar bisa ditampilkan saat offline.
  Future<bool> cacheSurahList(List<Surah> surahs) {
    final payload = <String, dynamic>{
      'cachedAt': DateTime.now().toIso8601String(),
      'data': surahs.map((surah) => surah.toJson()).toList(),
    };
    return _prefs.setString(surahListCacheKey, jsonEncode(payload));
  }

  /// Memuat cache daftar surah, termasuk format lama berupa array langsung.
  CachedSurahList? loadCachedSurahList() {
    final raw = _prefs.getString(surahListCacheKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      final List<dynamic> data;
      DateTime cachedAt = DateTime.now();
      if (decoded is List) {
        data = decoded;
      } else if (decoded is Map) {
        final rawData = decoded['data'];
        if (rawData is! List) return null;
        data = rawData;
        cachedAt = readDate(decoded['cachedAt']) ?? DateTime.now();
      } else {
        return null;
      }

      final surahs = data
          .whereType<Map>()
          .map((item) => Surah.fromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false);
      if (surahs.isEmpty) return null;
      return CachedSurahList(surahs: surahs, cachedAt: cachedAt);
    } on FormatException {
      return null;
    }
  }
}
