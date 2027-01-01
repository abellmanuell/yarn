/// 940 → "940", 1284 → "1.2k".
String compactCount(int count) {
  if (count < 1000) return '$count';
  final tenths = count ~/ 100;
  return tenths % 10 == 0 || tenths >= 100
      ? '${tenths ~/ 10}k'
      : '${tenths / 10}k';
}
