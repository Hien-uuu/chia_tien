import 'dart:async';
import 'dart:math';

import 'package:chia_tien/core/utils/lan_host.dart';
import 'package:chia_tien/data/datasources/local/hive_local_storage.dart';
import 'package:chia_tien/data/datasources/remote/local_share_server.dart';
import 'package:chia_tien/data/share/share_bundle.dart';
import 'package:chia_tien/data/share/share_uri.dart';
import 'package:chia_tien/domain/repositories/ledger_repository.dart';
import 'package:chia_tien/domain/repositories/profile_repository.dart';
import 'package:flutter/foundation.dart';

enum ShareSessionPhase { idle, starting, active, stopping, error }

/// Presentation — điều phối phiên Share (Máy A: server + QR).
class ShareSessionProvider extends ChangeNotifier {
  ShareSessionProvider({
    required HiveLocalStorage storage,
    required LedgerRepository ledger,
    required ProfileRepository profile,
  })  : _storage = storage,
        _ledger = ledger,
        _profile = profile;

  ShareSessionProvider.stub()
      : _storage = HiveLocalStorage.instance,
        _ledger = null,
        _profile = null;

  final HiveLocalStorage? _storage;
  final LedgerRepository? _ledger;
  final ProfileRepository? _profile;

  ShareSessionPhase _phase = ShareSessionPhase.idle;
  String? _groupId;
  String? _token;
  String? _hostIp;
  int? _port;
  LocalShareServer? _server;
  ShareBundle? _bundle;
  String? _lastError;
  DateTime? _expiresAt;

  ShareSessionPhase get phase => _phase;
  String? get groupId => _groupId;
  String? get hostIp => _hostIp;
  int? get port => _port;
  ShareBundle? get bundle => _bundle;
  String? get lastError => _lastError;
  DateTime? get expiresAt => _expiresAt;
  bool get isActive => _phase == ShareSessionPhase.active && _server != null;

  String? get qrPayload {
    final ip = _hostIp;
    final port = _port;
    final token = _token;
    final groupId = _groupId;
    if (ip == null || port == null || token == null || groupId == null) {
      return null;
    }
    return ShareViewUri.buildPayload(
      host: ip,
      port: port,
      token: token,
      groupId: groupId,
    );
  }

  Future<void> startShare({
    required String groupId,
    String? hostIp,
    String? hostDisplayName,
  }) async {
    if (_storage == null || _ledger == null) return;
    if (_phase == ShareSessionPhase.starting || isActive) return;

    _phase = ShareSessionPhase.starting;
    _lastError = null;
    _groupId = groupId;
    notifyListeners();

    try {
      await stopShare();
      final token = _randomToken();
      final bundle = await ShareBundle.build(
        storage: _storage,
        groupId: groupId,
        ledger: _ledger,
        profile: _profile,
        hostDisplayName: hostDisplayName,
      );
      final server = LocalShareServer(token: token, bundle: bundle);
      final boundPort = await server.start();

      _token = token;
      _bundle = bundle;
      _server = server;
      _port = boundPort;
      _hostIp = hostIp ?? await resolveLanHostIp() ?? '127.0.0.1';
      _expiresAt = server.expiresAt;
      _phase = ShareSessionPhase.active;
      notifyListeners();
    } catch (e) {
      _phase = ShareSessionPhase.error;
      _lastError = e.toString();
      notifyListeners();
    }
  }

  Future<void> stopShare() async {
    _phase = ShareSessionPhase.stopping;
    notifyListeners();
    await _server?.stop();
    _server = null;
    _token = null;
    _bundle = null;
    _port = null;
    _expiresAt = null;
    _phase = ShareSessionPhase.idle;
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(stopShare());
    super.dispose();
  }

  static String _randomToken() {
    final bytes = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}
