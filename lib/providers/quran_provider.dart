import 'package:flutter/foundation.dart';

import '../models/surah.dart';
import '../services/local_storage_service.dart';
import '../services/quran_api_service.dart';

/// Mengelola daftar surah, loading, error, dan fallback cache offline.
class QuranProvider extends ChangeNotifier {
  QuranProvider(this._api, this._storage) {
    final cached = _storage.loadCachedSurahList();
    if (cached != null) {
      _surahs = cached.surahs;
      _cachedAt = cached.cachedAt;
    }
  }

  final QuranApiService _api;
  final LocalStorageService _storage;

  List<Surah> _surahs = <Surah>[];
  bool _isLoading = false;
  bool _isOffline = false;
  String? _error;
  DateTime? _cachedAt;

  List<Surah> get surahs => List.unmodifiable(_surahs);
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  String? get error => _error;
  DateTime? get cachedAt => _cachedAt;
  bool get hasData => _surahs.isNotEmpty;
  bool get hasError => _error != null && _surahs.isEmpty;

  /// Memuat daftar surah dari API; bila gagal, pakai cache lokal.
  Future<void> load({bool forceRefresh = false}) async {
    if (_isLoading) return;
    if (hasData && !forceRefresh && !_isOffline) {
      // Data sudah tersedia dan bukan berasal dari cache; tidak perlu fetch ulang.
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _api.fetchSurahList();
      _surahs = result;
      _isOffline = false;
      _cachedAt = DateTime.now();
      await _storage.cacheSurahList(result);
    } catch (exception) {
      final cached = _storage.loadCachedSurahList();
      if (cached != null) {
        _surahs = cached.surahs;
        _cachedAt = cached.cachedAt;
        _isOffline = true;
        _error = exception.toString();
      } else {
        _error = exception.toString();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => load(forceRefresh: true);
}
