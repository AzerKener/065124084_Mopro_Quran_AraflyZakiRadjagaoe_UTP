import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_arafly/models/app_settings.dart';
import 'package:flutter_arafly/models/bookmark.dart';
import 'package:flutter_arafly/models/last_read.dart';
import 'package:flutter_arafly/models/surah.dart';
import 'package:flutter_arafly/services/local_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalStorageService storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    storage = LocalStorageService(prefs);
  });

  test('menyimpan dan memuat bookmark', () async {
    final bookmark = Bookmark(
      surahNomor: 1,
      namaLatin: 'Al-Fatihah',
      nomorAyat: 1,
      teksArab: 'بِسْمِ اللّٰهِ',
      teksIndonesia: 'Dengan nama Allah',
      catatan: 'Dibaca setiap shalat',
      createdAt: DateTime.utc(2026, 11, 30),
    );

    await storage.saveBookmarks([bookmark]);
    final result = storage.loadBookmarks();

    expect(result, hasLength(1));
    expect(result.first.catatan, 'Dibaca setiap shalat');
  });

  test('menyimpan dan memuat last read', () async {
    final lastRead = LastRead(
      surahNomor: 2,
      namaLatin: 'Al-Baqarah',
      nomorAyat: 255,
      updatedAt: DateTime.utc(2026, 11, 30, 12),
    );

    await storage.saveLastRead(lastRead);
    final result = storage.loadLastRead();

    expect(result?.surahNomor, 2);
    expect(result?.nomorAyat, 255);
  });

  test('menyimpan dan memuat pengaturan', () async {
    const settings = AppSettings(
      arabFontSize: 32,
      showLatin: false,
      showTranslation: true,
      themeMode: ThemeMode.dark,
    );

    await storage.saveSettings(settings);
    final result = storage.loadSettings();

    expect(result.arabFontSize, 32);
    expect(result.showLatin, isFalse);
    expect(result.themeMode, ThemeMode.dark);
  });

  test('cache daftar surah dapat dimuat kembali', () async {
    const surah = Surah(
      nomor: 1,
      nama: 'الفاتحة',
      namaLatin: 'Al-Fatihah',
      jumlahAyat: 7,
      tempatTurun: 'Mekah',
      arti: 'Pembukaan',
      deskripsi: '',
      audioFull: <String, String>{},
    );

    await storage.cacheSurahList([surah]);
    final result = storage.loadCachedSurahList();

    expect(result, isNotNull);
    expect(result!.surahs, hasLength(1));
    expect(result.surahs.first.namaLatin, 'Al-Fatihah');
  });
}
