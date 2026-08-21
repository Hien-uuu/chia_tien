import 'dart:convert';

import 'package:chia_tien/core/constants/share_config.dart';
import 'package:chia_tien/data/share/share_bundle.dart';
import 'package:chia_tien/data/share/share_uri.dart';
import 'package:http/http.dart' as http;

class ShareRemoteClient {
  ShareRemoteClient({http.Client? client}) : _http = client ?? http.Client();

  final http.Client _http;

  Future<bool> checkHealth(ShareViewUri target) async {
    final url = Uri.parse(
      '${target.baseUrl}${ShareConfig.viewPath(target.token, ShareConfig.apiHealth)}',
    );
    try {
      final res = await _http.get(url).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return false;
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      return json['ok'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<ShareManifest> fetchManifest(ShareViewUri target) async {
    final url = Uri.parse(
      '${target.baseUrl}${ShareConfig.viewPath(target.token, ShareConfig.apiManifest)}',
    );
    final res = await _http.get(url).timeout(const Duration(seconds: 15));
    if (res.statusCode == 404 || res.statusCode == 410) {
      throw ShareRemoteException('Phiên chia sẻ đã kết thúc hoặc mã không hợp lệ.');
    }
    if (res.statusCode != 200) {
      throw ShareRemoteException('Không tải được manifest (HTTP ${res.statusCode}).');
    }
    return ShareManifest.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<ShareBundle> fetchBundle(ShareViewUri target) async {
    final url = Uri.parse(
      '${target.baseUrl}${ShareConfig.viewPath(target.token, ShareConfig.apiBundle)}',
    );
    final res = await _http.get(url).timeout(const Duration(seconds: 30));
    if (res.statusCode == 404 || res.statusCode == 410) {
      throw ShareRemoteException('Phiên chia sẻ đã kết thúc hoặc mã không hợp lệ.');
    }
    if (res.statusCode != 200) {
      throw ShareRemoteException('Không tải được dữ liệu (HTTP ${res.statusCode}).');
    }
    return ShareBundle.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }
}

class ShareRemoteException implements Exception {
  ShareRemoteException(this.message);
  final String message;
  @override
  String toString() => message;
}
