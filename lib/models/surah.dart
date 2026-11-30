import '../utils/json_helpers.dart';

/// Model ringkas daftar surah dari endpoint GET /surat.
class Surah {
  const Surah({
    required this.nomor,
    required this.nama,
    required this.namaLatin,
    required this.jumlahAyat,
    required this.tempatTurun,
    required this.arti,
    required this.deskripsi,
    required this.audioFull,
  });

  final int nomor;
  final String nama;
  final String namaLatin;
  final int jumlahAyat;
  final String tempatTurun;
  final String arti;
  final String deskripsi;
  final Map<String, String> audioFull;

  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      nomor: readInt(json['nomor']),
      nama: readString(json['nama']),
      namaLatin: readString(json['namaLatin']),
      jumlahAyat: readInt(json['jumlahAyat']),
      tempatTurun: readString(json['tempatTurun']),
      arti: readString(json['arti']),
      deskripsi: readString(json['deskripsi']),
      audioFull: readStringMap(json['audioFull']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'nomor': nomor,
      'nama': nama,
      'namaLatin': namaLatin,
      'jumlahAyat': jumlahAyat,
      'tempatTurun': tempatTurun,
      'arti': arti,
      'deskripsi': deskripsi,
      'audioFull': audioFull,
    };
  }

  String get tempatTurunLabel {
    return tempatTurun.toLowerCase().contains('madinah')
        ? 'Madaniyah'
        : 'Makkiyah';
  }
}
