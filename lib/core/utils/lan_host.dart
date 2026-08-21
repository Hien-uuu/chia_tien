import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;

/// Tìm IPv4 LAN (Wi-Fi) để máy khác kết nối HTTP server trên host.
Future<String?> resolveLanHostIp() async {
  if (kIsWeb) return null;
  try {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLinkLocal: false,
    );
    for (final iface in interfaces) {
      for (final addr in iface.addresses) {
        final ip = addr.address;
        if (ip.startsWith('127.')) continue;
        if (ip.startsWith('169.254.')) continue;
        return ip;
      }
    }
  } catch (_) {}
  return null;
}
