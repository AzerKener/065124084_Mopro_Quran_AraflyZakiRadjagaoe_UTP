import '../utils/json_helpers.dart';

/// Bookmark ayat beserta catatan pribadi pengguna.
class Bookmark {
  const Bookmark({
    required this.surahNomor,
    required this.namaLatin,
    required this.nomorAyat,
    required this.teksArab,
    required this.teksIndonesia,
    required this.catatan,
    required this.createdAt,
  });

  final int surahNomor;
  final String namaLatin;
  final int nomorAyat;
  final String teksArab;
  final String teksIndonesia;
  final String catatan;
  final DateTime createdAt;

  String get key => '$surahNomor:$nomorAyat';

  factory Bookmark.fromJson(Map<String, dynamic> json) {
    return Bookmark(
      surahNomor: readInt(json['surahNomor']),
      namaLatin: readString(json['namaLatin']),
      nomorAyat: readInt(json['nomorAyat']),
      teksArab: readString(json['teksArab']),
      teksIndonesia: readString(json['teksIndonesia']),
      catatan: readString(json['catatan']),
      createdAt: readDate(json['createdAt']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'surahNomor': surahNomor,
      'namaLatin': namaLatin,
      'nomorAyat': nomorAyat,
      'teksArab': teksArab,
      'teksIndonesia': teksIndonesia,
      'catatan': catatan,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Bookmark copyWith({String? catatan}) {
    return Bookmark(
      surahNomor: surahNomor,
      namaLatin: namaLatin,
      nomorAyat: nomorAyat,
      teksArab: teksArab,
      teksIndonesia: teksIndonesia,
      catatan: catatan ?? this.catatan,
      createdAt: createdAt,
    );
  }
}
