import '../utils/json_helpers.dart';

/// Model satu ayat dari endpoint GET /surat/{nomor}.
class Ayat {
  const Ayat({
    required this.nomorAyat,
    required this.teksArab,
    required this.teksLatin,
    required this.teksIndonesia,
    required this.audio,
  });

  final int nomorAyat;
  final String teksArab;
  final String teksLatin;
  final String teksIndonesia;
  final Map<String, String> audio;

  factory Ayat.fromJson(Map<String, dynamic> json) {
    return Ayat(
      nomorAyat: readInt(json['nomorAyat']),
      teksArab: readString(json['teksArab']),
      teksLatin: readString(json['teksLatin']),
      teksIndonesia: readString(json['teksIndonesia']),
      audio: readStringMap(json['audio']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'nomorAyat': nomorAyat,
      'teksArab': teksArab,
      'teksLatin': teksLatin,
      'teksIndonesia': teksIndonesia,
      'audio': audio,
    };
  }
}
