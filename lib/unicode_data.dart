library unicodedata;

import 'src/data.dart';
export 'src/char_info.dart';

/// Returns the Unicode name for the given code point.
/// If the character has no name and [fallback] is supplied, returns it;
/// otherwise throws a [StateError].
String name(int codePoint, [String? fallback]) {
  final info = unicodeData[codePoint];
  if (info != null && info.name.isNotEmpty) return info.name;
  if (fallback != null) return fallback;
  throw StateError(
    'no name found for U+${codePoint.toRadixString(16).toUpperCase()}',
  );
}

/// Looks up a character by its Unicode name.
/// Returns the code point or `null` if not found.
int? lookup(String name) {
  for (final entry in unicodeData.entries) {
    if (entry.value.name == name) return entry.key;
  }
  return null;
}

String category(int cp) => unicodeData[cp]?.category ?? 'Cn';
String bidirectional(int cp) => unicodeData[cp]?.bidiClass ?? '';
int combining(int cp) => unicodeData[cp]?.combiningClass ?? 0;
int? decimal(int cp, [int? fallback]) => unicodeData[cp]?.decimal ?? fallback;
int? digit(int cp, [int? fallback]) => unicodeData[cp]?.digit ?? fallback;
num? numeric(int cp, [num? fallback]) => unicodeData[cp]?.numeric ?? fallback;
String eastAsianWidth(int cp) => unicodeData[cp]?.eastAsianWidth ?? 'N';
