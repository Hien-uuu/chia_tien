/// Parse số từ ô nhập (bỏ ký tự không phải chữ số).
int? parseVndInput(String raw) {
  final digits = raw.replaceAll(RegExp(r'[^\d]'), '');
  if (digits.isEmpty) return null;
  return int.tryParse(digits);
}

/// Nhập nhanh: `50k`, `1.5tr`, `2 triệu`, `50000`, `100.000`.
int? parseQuickVndAmount(String raw) {
  final s = raw.trim().toLowerCase();
  if (s.isEmpty) return null;
  final tr = RegExp(
    r'(\d+(?:[.,]\d+)?)\s*(tr|triệu|trieu)\b',
    caseSensitive: false,
  ).firstMatch(s);
  if (tr != null) {
    final v = double.tryParse(tr.group(1)!.replaceAll(',', '.'));
    if (v != null && v > 0) return (v * 1000000).round();
  }
  final k = RegExp(r'(\d+(?:[.,]\d+)?)\s*k\b', caseSensitive: false).firstMatch(s);
  if (k != null) {
    final v = double.tryParse(k.group(1)!.replaceAll(',', '.'));
    if (v != null && v > 0) return (v * 1000).round();
  }
  return parseVndInput(raw);
}

/// Phần mô tả còn lại sau khi lược bỏ các đoạn tiền trong [raw].
String? titleFromQuickInput(String raw) {
  var t = raw.trim();
  if (t.isEmpty) return null;
  t = t.replaceAll(RegExp(r'\d{1,3}(?:\.\d{3})+(?!\d)'), ' ');
  t = t.replaceAll(
    RegExp(r'\d+(?:[.,]\d+)?\s*(tr|triệu|trieu)\b', caseSensitive: false),
    ' ',
  );
  t = t.replaceAll(RegExp(r'\d+(?:[.,]\d+)?\s*k\b', caseSensitive: false), ' ');
  t = t.replaceAll(RegExp(r'\b\d+\b'), ' ');
  t = t.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (t.length < 2) return null;
  return t[0].toUpperCase() + t.substring(1);
}

/// Chia đều [total] cho [n] phần (đồng), phần dư +1 cho các phần đầu.
List<int> splitEqualInt(int total, int n) {
  if (n <= 0) return const [];
  final base = total ~/ n;
  final rem = total % n;
  return List.generate(n, (i) => base + (i < rem ? 1 : 0));
}

/// Định dạng tiền VND (không dùng intl để giữ dependency tối thiểu).
String formatVnd(int amount, {bool showSign = false}) {
  final neg = amount < 0;
  final n = neg ? -amount : amount;
  final s = n.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  final core = '$buf đ';
  if (!showSign) return neg ? '-$core' : core;
  if (amount > 0) return '+$core';
  if (amount < 0) return '-${formatVnd(-amount)}';
  return core;
}

String formatVndShort(int amount) {
  if (amount.abs() >= 1000000) {
    final v = amount / 1000000;
    return '${v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1)}M';
  }
  if (amount.abs() >= 1000) {
    final k = amount / 1000;
    return '${k.round()}k';
  }
  return '$amount';
}

String formatRelativeTime(int millis) {
  final t = DateTime.fromMillisecondsSinceEpoch(millis);
  final now = DateTime.now();
  final diff = now.difference(t);
  if (diff.inMinutes < 1) return 'Vừa xong';
  if (diff.inHours < 1) return 'Cập nhật ${diff.inMinutes} phút trước';
  if (diff.inHours < 24) return 'Cập nhật ${diff.inHours} giờ trước';
  if (diff.inDays < 7) return 'Cập nhật ${diff.inDays} ngày trước';
  return 'Cập nhật ${t.day}/${t.month}/${t.year}';
}
