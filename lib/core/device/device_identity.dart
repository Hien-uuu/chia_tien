import 'package:chia_tien/core/constants/app_constants.dart';
import 'package:chia_tien/data/datasources/local/hive_local_storage.dart';
import 'package:uuid/uuid.dart';

/// Định danh thiết bị — lưu Hive metadata (không BLE).
class DeviceIdentity {
  DeviceIdentity._();

  static final _uuid = Uuid();

  static Future<String> getOrCreatePublicId(HiveLocalStorage storage) async {
    final existing = storage.getMetadata(AppConstants.metadataDevicePublicId);
    if (existing != null && existing.isNotEmpty) return existing;
    final id = _uuid.v4();
    await storage.setMetadata(AppConstants.metadataDevicePublicId, id);
    return id;
  }

  static String shortDisplayCode(String publicId) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    var h = publicId.hashCode.abs();
    if (h == 0) h = 1;
    final buf = StringBuffer();
    for (var i = 0; i < 6; i++) {
      buf.write(chars[h % chars.length]);
      h = h ~/ chars.length + i * 17;
      if (h == 0) h = publicId.codeUnitAt(i % publicId.length);
    }
    return buf.toString();
  }

  static String pairingQrPayload(String publicId) =>
      'chia://pair?d=${Uri.encodeComponent(publicId)}';

  static String profileCardQrPayload(String encryptedPayload) => Uri(
        scheme: 'chia',
        host: 'profile',
        queryParameters: <String, String>{'p': encryptedPayload},
      ).toString();

  static String? parseProfileCardEncrypted(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme != 'chia' || uri.host != 'profile') {
      return null;
    }
    final p = uri.queryParameters['p'];
    if (p == null || p.isEmpty) return null;
    return p;
  }

  static String inviteQrPayload({
    required String inviteId,
    required String fromPeerPublicId,
    required String toPeerPublicId,
    required String fromDisplayName,
  }) {
    return Uri(
      scheme: 'chia',
      host: 'invite',
      queryParameters: <String, String>{
        'i': normPeerId(inviteId),
        'from': normPeerId(fromPeerPublicId),
        'to': normPeerId(toPeerPublicId),
        'fn': fromDisplayName,
      },
    ).toString();
  }

  static InviteQrParts? parseInviteUri(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme != 'chia' || uri.host != 'invite') {
      return null;
    }
    final i = uri.queryParameters['i'];
    final from = uri.queryParameters['from'];
    final to = uri.queryParameters['to'];
    final fn = uri.queryParameters['fn'];
    if (i == null || from == null || to == null || fn == null) return null;
    if (i.isEmpty || from.isEmpty || to.isEmpty || fn.isEmpty) return null;
    return InviteQrParts(
      inviteId: normPeerId(i),
      fromPeerPublicId: normPeerId(from),
      toPeerPublicId: normPeerId(to),
      fromDisplayName: fn,
    );
  }

  static String inviteAckQrPayload({
    required String inviteId,
    required String responderPeerPublicId,
    required String inviterPeerPublicId,
    required String responderDisplayName,
  }) {
    return Uri(
      scheme: 'chia',
      host: 'invite-ack',
      queryParameters: <String, String>{
        'i': normPeerId(inviteId),
        'from': normPeerId(responderPeerPublicId),
        'to': normPeerId(inviterPeerPublicId),
        'fn': responderDisplayName,
      },
    ).toString();
  }

  static InviteAckQrParts? parseInviteAckUri(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme != 'chia' || uri.host != 'invite-ack') {
      return null;
    }
    final i = uri.queryParameters['i'];
    final from = uri.queryParameters['from'];
    final to = uri.queryParameters['to'];
    final fn = uri.queryParameters['fn'];
    if (i == null || from == null || to == null || fn == null) return null;
    if (i.isEmpty || from.isEmpty || to.isEmpty || fn.isEmpty) return null;
    return InviteAckQrParts(
      inviteId: normPeerId(i),
      responderPeerPublicId: normPeerId(from),
      inviterPeerPublicId: normPeerId(to),
      responderDisplayName: fn,
    );
  }

  static String normPeerId(String id) => id.trim().toLowerCase();

  static String? parsePublicIdFromQr(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null) return null;
    if (uri.scheme != 'chia' || uri.host != 'pair') return null;
    return uri.queryParameters['d'];
  }

  static String? parsePublicIdOrUuid(String raw) {
    var t = raw.trim();
    if (t.isEmpty) return null;
    final fromUri = parsePublicIdFromQr(t);
    if (fromUri != null && fromUri.isNotEmpty) return fromUri;
    t = t.replaceAll(RegExp(r'[\s{}]'), '');
    final uuidRe = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );
    if (uuidRe.hasMatch(t)) return t.toLowerCase();
    return null;
  }
}

class InviteQrParts {
  const InviteQrParts({
    required this.inviteId,
    required this.fromPeerPublicId,
    required this.toPeerPublicId,
    required this.fromDisplayName,
  });

  final String inviteId;
  final String fromPeerPublicId;
  final String toPeerPublicId;
  final String fromDisplayName;
}

class InviteAckQrParts {
  const InviteAckQrParts({
    required this.inviteId,
    required this.responderPeerPublicId,
    required this.inviterPeerPublicId,
    required this.responderDisplayName,
  });

  final String inviteId;
  final String responderPeerPublicId;
  final String inviterPeerPublicId;
  final String responderDisplayName;
}
