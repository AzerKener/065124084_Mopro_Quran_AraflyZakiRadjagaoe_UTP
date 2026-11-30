import 'ayat.dart';
import 'surah.dart';
import '../utils/json_helpers.dart';

/// Ringkasan surah untuk tombol navigasi sebelumnya/berikutnya.
class SurahRef {
  const SurahRef({
    required this.nomor,
    required this.nama,
    required this.namaLatin,
    required this.jumlahAyat,
  });

  final int nomor;
  final String nama;
  final String namaLatin;
  final int jumlahAyat;

  factory SurahRef.fromJson(Map<String, dynamic> json) {
    return SurahRef(
      nomor: readInt(json['nomor']),
      nama: readString(json['nama']),
      namaLatin: readString(json['namaLatin']),
      jumlahAyat: readInt(json['jumlahAyat']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'nomor': nomor,
      'nama': nama,
      'namaLatin': namaLatin,
      'jumlahAyat': jumlahAyat,
    };
  }
}

/// Detail surah beserta daftar ayat dan navigasi surah.
class SurahDetail {
  const SurahDetail({
    required this.surah,
    required this.ayat,
    required this.suratSelanjutnya,
    required this.suratSebelumnya,
  });

  final Surah surah;
  final List<Ayat> ayat;
  final SurahRef? suratSelanjutnya;
  final SurahRef? suratSebelumnya;

  factory SurahDetail.fromJson(Map<String, dynamic> json) {
    final rawAyat = json['ayat'];
    final ayat = rawAyat is List
        ? rawAyat
              .whereType<Map>()
              .map((item) => Ayat.fromJson(Map<String, dynamic>.from(item)))
              .toList(growable: false)
        : <Ayat>[];

    return SurahDetail(
      surah: Surah.fromJson(json),
      ayat: ayat,
      suratSelanjutnya: _readRef(json['suratSelanjutnya']),
      suratSebelumnya: _readRef(json['suratSebelumnya']),
    );
  }

  /// API mengembalikan objek, null, atau boolean false untuk navigasi surah.
  static SurahRef? _readRef(dynamic value) {
    if (value is Map) {
      return SurahRef.fromJson(Map<String, dynamic>.from(value));
    }
    return null;
  }
}
