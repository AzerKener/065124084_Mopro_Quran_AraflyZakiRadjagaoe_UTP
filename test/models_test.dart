import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_arafly/models/app_settings.dart';
import 'package:flutter_arafly/models/bookmark.dart';
import 'package:flutter_arafly/models/surah.dart';
import 'package:flutter_arafly/models/surah_detail.dart';

void main() {
  group('Surah', () {
    test('parsing data surah dari API', () {
      final surah = Surah.fromJson(const {
        'nomor': 1,
        'nama': 'الفاتحة',
        'namaLatin': 'Al-Fatihah',
        'jumlahAyat': 7,
        'tempatTurun': 'Mekah',
        'arti': 'Pembukaan',
        'deskripsi': 'Surat pembukaan',
        'audioFull': {'01': 'https://example.com/001.mp3'},
      });

      expect(surah.nomor, 1);
      expect(surah.namaLatin, 'Al-Fatihah');
      expect(surah.audioFull['01'], 'https://example.com/001.mp3');
      expect(surah.tempatTurunLabel, 'Makkiyah');
    });

    test('nilai null tetap aman', () {
      final surah = Surah.fromJson(const {});
      expect(surah.nomor, 0);
      expect(surah.namaLatin, '');
      expect(surah.audioFull, isEmpty);
    });
  });

  group('SurahDetail', () {
    test('parsing ayat dan navigasi false', () {
      final detail = SurahDetail.fromJson(const {
        'nomor': 1,
        'nama': 'الفاتحة',
        'namaLatin': 'Al-Fatihah',
        'jumlahAyat': 7,
        'tempatTurun': 'Mekah',
        'arti': 'Pembukaan',
        'deskripsi': '',
        'audioFull': <String, dynamic>{},
        'ayat': [
          {
            'nomorAyat': 1,
            'teksArab': 'بِسْمِ اللّٰهِ',
            'teksLatin': 'Bismillah',
            'teksIndonesia': 'Dengan nama Allah',
            'audio': {'01': 'https://example.com/001001.mp3'},
          },
        ],
        'suratSelanjutnya': {
          'nomor': 2,
          'nama': 'البقرة',
          'namaLatin': 'Al-Baqarah',
          'jumlahAyat': 286,
        },
        'suratSebelumnya': false,
      });

      expect(detail.ayat, hasLength(1));
      expect(detail.ayat.first.teksArab, 'بِسْمِ اللّٰهِ');
      expect(detail.suratSelanjutnya?.nomor, 2);
      expect(detail.suratSebelumnya, isNull);
    });
  });

  group('Bookmark', () {
    test('round trip JSON mempertahankan catatan', () {
      final bookmark = Bookmark(
        surahNomor: 2,
        namaLatin: 'Al-Baqarah',
        nomorAyat: 255,
        teksArab: 'اللّٰهُ لَآ اِلٰهَ اِلَّا هُوَ',
        teksIndonesia: 'Allah, tidak ada tuhan selain Dia.',
        catatan: 'Ayat Kursi',
        createdAt: DateTime.utc(2026, 11, 30, 10),
      );

      final result = Bookmark.fromJson(bookmark.toJson());
      expect(result.key, '2:255');
      expect(result.catatan, 'Ayat Kursi');
      expect(result.createdAt, DateTime.utc(2026, 11, 30, 10));
    });
  });

  group('AppSettings', () {
    test('default dan parsing theme mode', () {
      const defaults = AppSettings();
      expect(defaults.arabFontSize, 28);
      expect(defaults.themeMode, ThemeMode.system);

      final parsed = AppSettings.fromJson(const {
        'arabFontSize': 34,
        'showLatin': false,
        'showTranslation': true,
        'themeMode': 'dark',
      });
      expect(parsed.arabFontSize, 34);
      expect(parsed.showLatin, isFalse);
      expect(parsed.themeMode, ThemeMode.dark);
    });
  });
}
