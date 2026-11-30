/// Helper parsing JSON yang aman terhadap nilai null atau tipe yang berbeda.
int readInt(dynamic value, {int fallback = 0}) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

double readDouble(dynamic value, {double fallback = 0}) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

String readString(dynamic value, {String fallback = ''}) {
  return value?.toString() ?? fallback;
}

bool readBool(dynamic value, {bool fallback = false}) {
  if (value is bool) return value;
  final text = value?.toString().toLowerCase();
  if (text == 'true') return true;
  if (text == 'false') return false;
  return fallback;
}

/// Mengubah objek audio dari API menjadi `Map<String, String>`.
Map<String, String> readStringMap(dynamic value) {
  if (value is! Map) return const <String, String>{};
  final result = <String, String>{};
  value.forEach((key, item) {
    if (item != null) result[key.toString()] = item.toString();
  });
  return result;
}

DateTime? readDate(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}
