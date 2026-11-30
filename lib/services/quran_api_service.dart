import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/surah.dart';
import '../models/surah_detail.dart';

/// Exception khusus agar pesan error API mudah ditampilkan ke pengguna.
class QuranApiException implements Exception {
  const QuranApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Service pengambilan data dari Public API EQuran.id.
class QuranApiService {
  QuranApiService({http.Client? client}) : _client = client ?? http.Client();

  static const String baseUrl = 'https://equran.id/api/v2';
  static const Duration timeout = Duration(seconds: 15);

  final http.Client _client;

  /// Mengambil daftar 114 surah.
  Future<List<Surah>> fetchSurahList() async {
    final payload = await _get('/surat');
    final data = payload['data'];
    if (data is! List) {
      throw const QuranApiException('Format daftar surah tidak dikenali.');
    }
    return data
        .whereType<Map>()
        .map((item) => Surah.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }

  /// Mengambil tafsir ringkas satu ayat dari EQuran.id.
  Future<String> fetchTafsir(int nomorSurah, int nomorAyat) async {
    final payload = await _get('/tafsir/$nomorSurah');
    final data = payload['data'];
    if (data is! Map) {
      throw const QuranApiException('Format tafsir tidak dikenali.');
    }
    final tafsir = data['tafsir'];
    if (tafsir is! List) {
      throw const QuranApiException('Tafsir untuk surah ini tidak tersedia.');
    }
    for (final item in tafsir) {
      if (item is Map && item['ayat'] == nomorAyat) {
        final text = item['teks'];
        if (text is String && text.trim().isNotEmpty) return text.trim();
      }
    }
    throw const QuranApiException('Tafsir untuk ayat ini tidak tersedia.');
  }

  /// Mengambil detail satu surah beserta seluruh ayat.
  Future<SurahDetail> fetchSurahDetail(int nomor) async {
    final payload = await _get('/surat/$nomor');
    final data = payload['data'];
    if (data is! Map) {
      throw const QuranApiException('Format detail surah tidak dikenali.');
    }
    return SurahDetail.fromJson(Map<String, dynamic>.from(data));
  }

  /// Request GET dengan timeout 15 detik dan pesan error yang jelas.
  Future<Map<String, dynamic>> _get(String path) async {
    try {
      final response = await _client
          .get(Uri.parse('$baseUrl$path'))
          .timeout(timeout);

      if (response.statusCode != 200) {
        throw QuranApiException(
          'Gagal memuat data (HTTP ${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map) {
        throw const QuranApiException('Format data tidak dikenali.');
      }
      return Map<String, dynamic>.from(decoded);
    } on QuranApiException {
      rethrow;
    } on TimeoutException {
      throw const QuranApiException(
        'Koneksi timeout. Periksa internet Anda lalu coba lagi.',
      );
    } on SocketException {
      throw const QuranApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      );
    } on http.ClientException {
      throw const QuranApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      );
    } on FormatException {
      throw const QuranApiException(
        'Format data dari server tidak dikenali.',
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
