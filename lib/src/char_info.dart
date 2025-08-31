class CharInfo {
  final String name;
  final String category;
  final String bidiClass;
  final int combiningClass;
  final int? decimal;
  final int? digit;
  final num? numeric;
  final String eastAsianWidth;

  const CharInfo({
    required this.name,
    required this.category,
    required this.bidiClass,
    required this.combiningClass,
    this.decimal,
    this.digit,
    this.numeric,
    required this.eastAsianWidth,
  });
}
