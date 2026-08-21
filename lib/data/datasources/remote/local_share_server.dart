import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:chia_tien/core/constants/share_config.dart';
import 'package:chia_tien/data/share/share_bundle.dart';

class LocalShareServer {
  LocalShareServer({
    required this.token,
    required this.bundle,
    this.port = ShareConfig.defaultPort,
    this.ttl = ShareConfig.sessionTtl,
  });

  final String token;
  final ShareBundle bundle;
  final int port;
  final Duration ttl;

  HttpServer? _server;
  Timer? _ttlTimer;
  DateTime? _expiresAt;

  bool get isRunning => _server != null;
  DateTime? get expiresAt => _expiresAt;

  Future<int> start() async {
    if (_server != null) return _server!.port;
    final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
    _server = server;
    _expiresAt = DateTime.now().add(ttl);
    _ttlTimer = Timer(ttl, stop);
    server.listen(_handleRequest);
    return server.port;
  }

  Future<void> stop() async {
    _ttlTimer?.cancel();
    _ttlTimer = null;
    final server = _server;
    _server = null;
    _expiresAt = null;
    await server?.close(force: true);
  }

  void _handleRequest(HttpRequest request) => unawaited(_respond(request));

  Future<void> _respond(HttpRequest request) async {
    try {
      if (request.method != 'GET') {
        await _writeJson(request.response, HttpStatus.methodNotAllowed, {'error': 'method_not_allowed'});
        return;
      }
      final path = request.uri.path;
      if (path == ShareConfig.viewPath(token, ShareConfig.apiHealth)) {
        await _writeJson(request.response, HttpStatus.ok, {'ok': true});
        return;
      }
      if (_server == null) {
        await _writeJson(request.response, HttpStatus.gone, {'error': 'session_ended'});
        return;
      }
      if (path == ShareConfig.viewPath(token, ShareConfig.apiManifest)) {
        await _writeJson(request.response, HttpStatus.ok, bundle.toManifest().toJson());
        return;
      }
      if (path == ShareConfig.viewPath(token, ShareConfig.apiBundle)) {
        await _writeJson(request.response, HttpStatus.ok, bundle.toJson());
        return;
      }
      await _writeJson(request.response, HttpStatus.notFound, {'error': 'not_found'});
    } catch (_) {
      try {
        request.response.statusCode = HttpStatus.internalServerError;
        await request.response.close();
      } catch (_) {}
    }
  }

  Future<void> _writeJson(HttpResponse response, int status, Map<String, dynamic> body) async {
    response.statusCode = status;
    response.headers.contentType = ContentType.json;
    response.write(jsonEncode(body));
    await response.close();
  }
}
