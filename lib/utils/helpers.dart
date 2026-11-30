import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Membersihkan tag HTML dari deskripsi surah bawaan API.
String stripHtml(String value) {
  return value
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), ' ')
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

/// Format tanggal singkat berbahasa Indonesia.
String formatDate(DateTime date) {
  return DateFormat('d MMM yyyy', 'id_ID').format(date.toLocal());
}

String labelTempatTurun(String tempatTurun) {
  return tempatTurun.toLowerCase().contains('madinah')
      ? 'Madaniyah'
      : 'Makkiyah';
}

String greetingForHour(int hour) {
  if (hour < 11) return 'Selamat pagi';
  if (hour < 15) return 'Selamat siang';
  if (hour < 18) return 'Selamat sore';
  return 'Selamat malam';
}

/// SnackBar dengan jarak bawah agar tidak tertutup bottom navigation.
void showAppSnackBar(
  BuildContext context,
  String message, {
  SnackBarAction? action,
  double bottomMargin = 96,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(16, 0, 16, bottomMargin),
        action: action,
      ),
    );
}
