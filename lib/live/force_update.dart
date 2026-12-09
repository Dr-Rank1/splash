/// Compare semver-ish `major.minor.patch` strings (ignores `+build`).
bool isBelowMinVersion(String current, String minimum) {
  List<int> parts(String v) {
    final core = v.split('+').first.split('-').first;
    return [
      for (final p in core.split('.')) int.tryParse(p) ?? 0,
    ];
  }

  final a = parts(current);
  final b = parts(minimum);
  final len = a.length > b.length ? a.length : b.length;
  for (var i = 0; i < len; i++) {
    final av = i < a.length ? a[i] : 0;
    final bv = i < b.length ? b[i] : 0;
    if (av < bv) return true;
    if (av > bv) return false;
  }
  return false;
}
