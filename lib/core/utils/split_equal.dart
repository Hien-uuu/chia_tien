/// Chia số nguyên (đồng) đều — phần dư +1 cho N người đầu (spec chia đều).
List<int> splitEqual(int total, int count) {
  if (count <= 0) return const [];
  final base = total ~/ count;
  final rem = total % count;
  return List.generate(count, (i) => base + (i < rem ? 1 : 0));
}
