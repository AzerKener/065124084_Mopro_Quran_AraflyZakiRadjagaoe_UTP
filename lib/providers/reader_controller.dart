import 'package:flutter/foundation.dart';

import '../models/surah_detail.dart';
import '../services/quran_api_service.dart';

/// State halaman baca untuk satu surah.
class ReaderController extends ChangeNotifier {
  ReaderController(this._api, {required this.nomor});

  final QuranApiService _api;
  final int nomor;

  SurahDetail? _detail;
  bool _isLoading = false;
  String? _error;

  SurahDetail? get detail => _detail;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasError => _error != null && _detail == null;

  /// Memuat detail surah beserta ayat-ayatnya.
  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _detail = await _api.fetchSurahDetail(nomor);
    } catch (exception) {
      _error = exception.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retry() => load();
}
