import 'package:chia_tien/core/device/device_identity.dart';
import 'package:chia_tien/data/datasources/local/hive_local_storage.dart';
import 'package:chia_tien/domain/entities/friend_entity.dart';
import 'package:chia_tien/domain/repositories/friend_invite_repository.dart';
import 'package:chia_tien/domain/repositories/friend_repository.dart';
import 'package:chia_tien/domain/repositories/profile_repository.dart';
import 'package:uuid/uuid.dart';

class HiveFriendInviteRepository implements FriendInviteRepository {
  HiveFriendInviteRepository(
    this._storage,
    this._friends,
    this._profile,
  );

  final HiveLocalStorage _storage;
  final FriendRepository _friends;
  final ProfileRepository _profile;
  static const _uuid = Uuid();

  Future<String> _myPeerId() =>
      DeviceIdentity.getOrCreatePublicId(_storage);

  @override
  Future<String> createOutgoingInvite({
    required String toPeerPublicId,
    required String fromDisplayName,
  }) async {
    final myId = DeviceIdentity.normPeerId(await _myPeerId());
    final to = DeviceIdentity.normPeerId(toPeerPublicId);
    if (to == myId) {
      throw StateError('Không thể gửi lời mời cho chính mình.');
    }
    final inviteId = DeviceIdentity.normPeerId(_uuid.v4());
    final now = DateTime.now().millisecondsSinceEpoch;
    final name = fromDisplayName.trim().isEmpty ? 'Bạn' : fromDisplayName.trim();
    await _storage.putFriendInvite(
      FriendInviteEntity(
        id: inviteId,
        fromPeerPublicId: myId,
        toPeerPublicId: to,
        fromDisplayName: name,
        status: 'open',
        createdAt: now,
        updatedAt: now,
      ).toMap(),
    );
    return DeviceIdentity.inviteQrPayload(
      inviteId: inviteId,
      fromPeerPublicId: myId,
      toPeerPublicId: to,
      fromDisplayName: name,
    );
  }

  @override
  Future<void> ensureIncomingFromScan(InviteQrParts parts) async {
    final myId = DeviceIdentity.normPeerId(await _myPeerId());
    if (parts.toPeerPublicId != myId) {
      throw StateError('Lời mời không gửi cho thiết bị này.');
    }
    if (parts.fromPeerPublicId == myId) {
      throw StateError('Mã không hợp lệ.');
    }
    if (_storage.getFriendInvite(parts.inviteId) != null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    await _storage.putFriendInvite(
      FriendInviteEntity(
        id: parts.inviteId,
        fromPeerPublicId: parts.fromPeerPublicId,
        toPeerPublicId: parts.toPeerPublicId,
        fromDisplayName: parts.fromDisplayName,
        status: 'open',
        createdAt: now,
        updatedAt: now,
      ).toMap(),
    );
  }

  @override
  Future<String> acceptInvite(String inviteId) async {
    final myId = DeviceIdentity.normPeerId(await _myPeerId());
    final id = DeviceIdentity.normPeerId(inviteId);
    final map = _storage.getFriendInvite(id);
    if (map == null) throw StateError('Không tìm thấy lời mời.');
    final inv = FriendInviteEntity.fromMap(map);
    if (inv.status != 'open') throw StateError('Lời mời đã xử lý.');
    if (inv.toPeerPublicId != myId) {
      throw StateError('Lời mời không dành cho bạn.');
    }
    final existing = await _friends.findByPeerPublicId(inv.fromPeerPublicId);
    if (existing == null) {
      await _friends.create(
        displayName: inv.fromDisplayName,
        peerPublicId: inv.fromPeerPublicId,
      );
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    await _storage.putFriendInvite(
      FriendInviteEntity(
        id: inv.id,
        fromPeerPublicId: inv.fromPeerPublicId,
        toPeerPublicId: inv.toPeerPublicId,
        fromDisplayName: inv.fromDisplayName,
        status: 'done',
        createdAt: inv.createdAt,
        updatedAt: now,
      ).toMap(),
    );
    final profile = await _profile.getLocalProfile();
    final name = (profile == null || profile.displayName.trim().isEmpty)
        ? 'Bạn'
        : profile.displayName.trim();
    return DeviceIdentity.inviteAckQrPayload(
      inviteId: id,
      responderPeerPublicId: myId,
      inviterPeerPublicId: inv.fromPeerPublicId,
      responderDisplayName: name,
    );
  }

  @override
  Future<void> declineInvite(String inviteId) async {
    final myId = DeviceIdentity.normPeerId(await _myPeerId());
    final id = DeviceIdentity.normPeerId(inviteId);
    final map = _storage.getFriendInvite(id);
    if (map == null) return;
    final inv = FriendInviteEntity.fromMap(map);
    if (inv.toPeerPublicId != myId || inv.status != 'open') return;
    final now = DateTime.now().millisecondsSinceEpoch;
    await _storage.putFriendInvite(
      FriendInviteEntity(
        id: inv.id,
        fromPeerPublicId: inv.fromPeerPublicId,
        toPeerPublicId: inv.toPeerPublicId,
        fromDisplayName: inv.fromDisplayName,
        status: 'declined',
        createdAt: inv.createdAt,
        updatedAt: now,
      ).toMap(),
    );
  }

  @override
  Future<void> applyInviteAck(InviteAckQrParts parts) async {
    final myId = DeviceIdentity.normPeerId(await _myPeerId());
    if (parts.inviterPeerPublicId != myId) {
      throw StateError('Mã hoàn tất không dành cho thiết bị này.');
    }
    final existing = await _friends.findByPeerPublicId(parts.responderPeerPublicId);
    if (existing == null) {
      await _friends.create(
        displayName: parts.responderDisplayName,
        peerPublicId: parts.responderPeerPublicId,
      );
    }
    final map = _storage.getFriendInvite(parts.inviteId);
    if (map == null) return;
    final inv = FriendInviteEntity.fromMap(map);
    final now = DateTime.now().millisecondsSinceEpoch;
    if (inv.fromPeerPublicId == myId &&
        inv.toPeerPublicId == parts.responderPeerPublicId &&
        inv.status == 'open') {
      await _storage.putFriendInvite(
        FriendInviteEntity(
          id: inv.id,
          fromPeerPublicId: inv.fromPeerPublicId,
          toPeerPublicId: inv.toPeerPublicId,
          fromDisplayName: inv.fromDisplayName,
          status: 'done',
          createdAt: inv.createdAt,
          updatedAt: now,
        ).toMap(),
      );
    }
  }

  @override
  Stream<List<FriendInviteEntity>> watchIncomingOpen() {
    return _storage.watchFriendInvites().asyncMap((rows) async {
      final myId = DeviceIdentity.normPeerId(await _myPeerId());
      return rows
          .map(FriendInviteEntity.fromMap)
          .where((i) => i.toPeerPublicId == myId && i.status == 'open')
          .toList();
    });
  }

  @override
  Stream<int> watchIncomingOpenCount() =>
      watchIncomingOpen().map((list) => list.length);

}
