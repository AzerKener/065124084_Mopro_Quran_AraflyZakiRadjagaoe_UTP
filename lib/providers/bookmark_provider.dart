import 'package:flutter/foundation.dart';

import '../models/ayat.dart';
import '../models/bookmark.dart';
import '../models/surah.dart';
import '../services/local_storage_service.dart';

/// Mengelola bookmark dan catatan pribadi pengguna.
class BookmarkProvider extends ChangeNotifier {
  BookmarkProvider(this._storage) : _bookmarks = _storage.loadBookmarks();

  final LocalStorageService _storage;
  final List<Bookmark> _bookmarks;

  List<Bookmark> get bookmarks => List.unmodifiable(_bookmarks);
  int get count => _bookmarks.length;

  bool isBookmarked(int surahNomor, int nomorAyat) {
    return _bookmarks.any(
      (bookmark) =>
          bookmark.surahNomor == surahNomor &&
          bookmark.nomorAyat == nomorAyat,
    );
  }

  Bookmark? findBookmark(int surahNomor, int nomorAyat) {
    for (final bookmark in _bookmarks) {
      if (bookmark.surahNomor == surahNomor &&
          bookmark.nomorAyat == nomorAyat) {
        return bookmark;
      }
    }
    return null;
  }

  /// Toggle bookmark dari halaman baca. Mengembalikan true bila ditambahkan.
  Future<bool> toggle({required Surah surah, required Ayat ayat}) async {
    final index = _bookmarks.indexWhere(
      (bookmark) =>
          bookmark.surahNomor == surah.nomor &&
          bookmark.nomorAyat == ayat.nomorAyat,
    );

    if (index >= 0) {
      _bookmarks.removeAt(index);
      notifyListeners();
      await _persist();
      return false;
    }

    _bookmarks.insert(
      0,
      Bookmark(
        surahNomor: surah.nomor,
        namaLatin: surah.namaLatin,
        nomorAyat: ayat.nomorAyat,
        teksArab: ayat.teksArab,
        teksIndonesia: ayat.teksIndonesia,
        catatan: '',
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
    await _persist();
    return true;
  }

  /// Menyimpan catatan. Catatan otomatis membuat bookmark bila belum ada.
  Future<void> saveNote({
    required Surah surah,
    required Ayat ayat,
    required String note,
  }) async {
    final trimmed = note.trim();
    final index = _bookmarks.indexWhere(
      (bookmark) =>
          bookmark.surahNomor == surah.nomor &&
          bookmark.nomorAyat == ayat.nomorAyat,
    );

    if (index >= 0) {
      _bookmarks[index] = _bookmarks[index].copyWith(catatan: trimmed);
    } else if (trimmed.isNotEmpty) {
      _bookmarks.insert(
        0,
        Bookmark(
          surahNomor: surah.nomor,
          namaLatin: surah.namaLatin,
          nomorAyat: ayat.nomorAyat,
          teksArab: ayat.teksArab,
          teksIndonesia: ayat.teksIndonesia,
          catatan: trimmed,
          createdAt: DateTime.now(),
        ),
      );
    } else {
      return;
    }

    notifyListeners();
    await _persist();
  }

  Future<void> updateNote(Bookmark bookmark, String note) async {
    final index = _bookmarks.indexWhere((item) => item.key == bookmark.key);
    if (index < 0) return;
    _bookmarks[index] = _bookmarks[index].copyWith(catatan: note.trim());
    notifyListeners();
    await _persist();
  }

  /// Menghapus bookmark berdasarkan index agar bisa dikembalikan (Undo).
  Future<Bookmark?> removeAt(int index) async {
    if (index < 0 || index >= _bookmarks.length) return null;
    final removed = _bookmarks.removeAt(index);
    notifyListeners();
    await _persist();
    return removed;
  }

  Future<void> restore(Bookmark bookmark, int index) async {
    final target = index.clamp(0, _bookmarks.length);
    _bookmarks.insert(target, bookmark);
    notifyListeners();
    await _persist();
  }

  Future<void> clearAll() async {
    _bookmarks.clear();
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() => _storage.saveBookmarks(_bookmarks);
}
