import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

const _unicodeDataUrl =
    'https://www.unicode.org/Public/UCD/latest/ucd/UnicodeData.txt';
const _eastAsianWidthUrl =
    'https://www.unicode.org/Public/UCD/latest/ucd/EastAsianWidth.txt';

const _outputFile = 'lib/src/data.dart';

class _CharInfo {
  final String name;
  final String category;
  final String bidiClass;
  final int combiningClass;
  final int? decimal;
  final int? digit;
  final num? numeric;
  final String eastAsianWidth;

  const _CharInfo({
    required this.name,
    required this.category,
    required this.bidiClass,
    required this.combiningClass,
    this.decimal,
    this.digit,
    this.numeric,
    required this.eastAsianWidth,
  });

  String toSourceLiteral() {
    return '''CharInfo(name:${_escapeString(name)},category:${_escapeString(category)},bidiClass:${_escapeString(bidiClass)},combiningClass:$combiningClass,decimal:$decimal,digit:$digit,numeric:$numeric,eastAsianWidth:${_escapeString(eastAsianWidth)})''';
  }

  static String _escapeString(String s) => jsonEncode(s);
}

Future<void> main() async {
  print('Downloading UnicodeData.txt...');
  final unicodeDataResponse = await http.get(Uri.parse(_unicodeDataUrl));
  if (unicodeDataResponse.statusCode != 200) {
    stderr.writeln('Failed to download UnicodeData.txt '
        '(status ${unicodeDataResponse.statusCode})');
    exit(1);
  }

  print('Downloading EastAsianWidth.txt...');
  final eawResponse = await http.get(Uri.parse(_eastAsianWidthUrl));
  if (eawResponse.statusCode != 200) {
    stderr.writeln('Failed to download EastAsianWidth.txt '
        '(status ${eawResponse.statusCode})');
    exit(1);
  }

  final eastAsianWidthMap = _parseEastAsianWidth(eawResponse.body);

  final entries = <String>[];
  final lines = LineSplitter.split(unicodeDataResponse.body);
  for (final line in lines) {
    if (line.trim().isEmpty) continue;

    final fields = line.split(';');
    if (fields.length < 15) continue;
    final codePoint = int.parse(fields[0], radix: 16);
    final name = fields[1];
    final category = fields[2];
    final combiningClass = int.parse(fields[3]);
    final bidiClass = fields[4];

    int? decimal;
    int? digit;
    num? numeric;

    if (fields[6].isNotEmpty) decimal = int.tryParse(fields[6]);

    if (fields[7].isNotEmpty) digit = int.tryParse(fields[7]);

    if (fields[8].isNotEmpty) {
      final numStr = fields[8];
      if (numStr.contains('/')) {
        final parts = numStr.split('/');
        if (parts.length == 2) {
          final numerator = double.tryParse(parts[0]) ?? 0;
          final denominator = double.tryParse(parts[1]) ?? 1;
          numeric = numerator / denominator;
        }
      } else {
        numeric = double.tryParse(numStr);
      }
    }

    final eastAsianWidth = eastAsianWidthMap[codePoint] ?? 'N';

    final info = _CharInfo(
      name: name,
      category: category,
      bidiClass: bidiClass,
      combiningClass: combiningClass,
      decimal: decimal,
      digit: digit,
      numeric: numeric,
      eastAsianWidth: eastAsianWidth,
    );

    entries.add('  0x${codePoint.toRadixString(16).padLeft(4, '0')}: ${info.toSourceLiteral()},');
  }

  final buffer = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND')
    ..writeln('// This file was produced by tool/generate_data.dart')
    ..writeln()
    ..writeln("import 'char_info.dart';")
    ..writeln()
    ..writeln('const Map<int, CharInfo> unicodeData = {')
    ..writeln(entries.join('\n'))
    ..writeln('};');

  final outFile = File(_outputFile);
  await outFile.create(recursive: true);
  await outFile.writeAsString(buffer.toString());

  print('Generated $_outputFile with ${entries.length} entries.');
}

Map<int, String> _parseEastAsianWidth(String raw) {
  final map = <int, String>{};
  final lines = LineSplitter.split(raw);
  for (final line in lines) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;

    final parts = trimmed.split(';');
    if (parts.length != 2) continue;

    final range = parts[0];
    var rawWidth = parts[1];

    final [width, ...] = rawWidth.split('#');

    if (range.contains('..')) {
      final bounds = range.split('..');
      final start = int.parse(bounds[0], radix: 16);
      final end = int.parse(bounds[1], radix: 16);
      for (var cp = start; cp <= end; cp++) {
        map[cp] = width.trim();
      }
    } else {
      final cp = int.parse(range, radix: 16);
      map[cp] = width.trim();
    }
  }
  return map;
}
