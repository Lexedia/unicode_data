import 'package:unicode_data/unicode_data.dart' as unicode_data;

void main(List<String> args) {
  final a = unicode_data.name('😭'.runes.first);
  print(a);
  print(unicode_data.name('❖'.runes.first));
}
