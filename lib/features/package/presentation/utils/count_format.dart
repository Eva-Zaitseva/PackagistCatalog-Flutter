/// Компактная запись больших чисел для экрана: 1265544714 → `1.3B`.
String compactCount(int count) {
  if (count >= 1000000000) {
    return '${_trimZero((count / 1000000000).toStringAsFixed(1))}B';
  }
  if (count >= 1000000) {
    return '${_trimZero((count / 1000000).toStringAsFixed(1))}M';
  }
  if (count >= 1000) {
    return '${_trimZero((count / 1000).toStringAsFixed(1))}K';
  }
  return '$count';
}

/// `1.0` → `1`, чтобы счётчик читался как в ЛР2: `1B`, а не `1.0B`.
String _trimZero(String value) {
  if (value.endsWith('.0')) return value.substring(0, value.length - 2);
  return value;
}
