class ShareViewUri {
  const ShareViewUri({
    required this.host,
    required this.port,
    required this.token,
    required this.groupId,
  });

  final String host;
  final int port;
  final String token;
  final String groupId;

  String get baseUrl => 'http://$host:$port';

  static String buildPayload({
    required String host,
    required int port,
    required String token,
    required String groupId,
  }) {
    return Uri(
      scheme: 'chia',
      host: 'view',
      queryParameters: <String, String>{
        'h': host,
        'p': port.toString(),
        't': token,
        'g': groupId,
      },
    ).toString();
  }

  static ShareViewUri? parse(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme != 'chia' || uri.host != 'view') return null;
    final h = uri.queryParameters['h'];
    final p = uri.queryParameters['p'];
    final t = uri.queryParameters['t'];
    final g = uri.queryParameters['g'];
    if (h == null || p == null || t == null || g == null) return null;
    if (h.isEmpty || t.isEmpty || g.isEmpty) return null;
    final port = int.tryParse(p);
    if (port == null || port <= 0 || port > 65535) return null;
    return ShareViewUri(host: h, port: port, token: t, groupId: g);
  }
}
