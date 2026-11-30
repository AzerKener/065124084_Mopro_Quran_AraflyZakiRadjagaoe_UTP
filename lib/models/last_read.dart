import '../utils/json_helpers.dart';

/// Posisi terakhir yang dibaca pengguna.
class LastRead {
  const LastRead({
    required this.surahNomor,
    required this.namaLatin,
    required this.nomorAyat,
    required this.updatedAt,
  });

  final int surahNomor;
  final String namaLatin;
  final int nomorAyat;
  final DateTime updatedAt;

  factory LastRead.fromJson(Map<String, dynamic> json) {
    return LastRead(
      surahNomor: readInt(json['surahNomor']),
      namaLatin: readString(json['namaLatin']),
      nomorAyat: readInt(json['nomorAyat'], fallback: 1),
      updatedAt: readDate(json['updatedAt']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'surahNomor': surahNomor,
      'namaLatin': namaLatin,
      'nomorAyat': nomorAyat,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
