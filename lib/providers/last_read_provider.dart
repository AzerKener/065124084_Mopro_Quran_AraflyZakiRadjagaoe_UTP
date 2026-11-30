import 'package:flutter/foundation.dart';

import '../models/last_read.dart';
import '../services/local_storage_service.dart';

/// Menyimpan dan memuat posisi baca terakhir pengguna.
class LastReadProvider extends ChangeNotifier {
  LastReadProvider(this._storage) : _lastRead = _storage.loadLastRead();

  final LocalStorageService _storage;
  LastRead? _lastRead;

  LastRead? get lastRead => _lastRead;

  /// Menyimpan posisi baca; penulisan disk dilakukan setelah state diperbarui.
  Future<void> save({
    required int surahNomor,
    required String namaLatin,
    required int nomorAyat,
  }) async {
    if (_lastRead != null &&
        _lastRead!.surahNomor == surahNomor &&
        _lastRead!.nomorAyat == nomorAyat) {
      return;
    }

    _lastRead = LastRead(
      surahNomor: surahNomor,
      namaLatin: namaLatin,
      nomorAyat: nomorAyat,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _storage.saveLastRead(_lastRead!);
  }
}
