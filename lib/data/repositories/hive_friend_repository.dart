import 'package:chia_tien/core/device/device_identity.dart';
import 'package:chia_tien/data/datasources/local/hive_local_storage.dart';
import 'package:chia_tien/domain/entities/friend_entity.dart';
import 'package:chia_tien/domain/repositories/friend_repository.dart';
import 'package:uuid/uuid.dart';

class HiveFriendRepository implements FriendRepository {
  HiveFriendRepository(this._storage);

  final HiveLocalStorage _storage;
  static const _uuid = Uuid();

  @override
  Future<List<FriendEntity>> getAll() async =>
      _storage.getAllFriends().map(FriendEntity.fromMap).toList();

  @override
  Stream<List<FriendEntity>> watchAll() =>
      _storage.watchFriends().map((rows) => rows.map(FriendEntity.fromMap).toList());

  @override
  Future<FriendEntity?> getById(String id) async {
    final map = _storage.getFriend(id);
    if (map == null) return null;
    return FriendEntity.fromMap(map);
  }

  @override
  Future<String> create({
    required String displayName,
    String? phone,
    String? email,
    String? peerPublicId,
    String? qrNoteUri,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    final peer = peerPublicId == null || peerPublicId.trim().isEmpty
        ? null
        : DeviceIdentity.normPeerId(peerPublicId);
    await _storage.putFriend(
      FriendEntity(
        id: id,
        displayName: displayName,
        phone: phone,
        email: email,
        peerPublicId: peer,
        qrNoteUri: qrNoteUri,
        createdAt: now,
        updatedAt: now,
      ).toMap(),
    );
    return id;
  }

  @override
  Future<FriendEntity?> findByPeerPublicId(String peerPublicId) async {
    final needle = DeviceIdentity.normPeerId(peerPublicId);
    for (final f in await getAll()) {
      if (f.peerPublicId == needle) return f;
      final p = f.phone?.trim();
      if (p == 'peer:$needle') return f;
    }
    return null;
  }

  @override
  Future<void> update(
    String id, {
    String? displayName,
    String? phone,
    String? email,
  }) async {
    final existing = await getById(id);
    if (existing == null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    await _storage.putFriend(
      FriendEntity(
        id: id,
        displayName: displayName ?? existing.displayName,
        phone: phone ?? existing.phone,
        email: email ?? existing.email,
        avatarUri: existing.avatarUri,
        qrNoteUri: existing.qrNoteUri,
        peerPublicId: existing.peerPublicId,
        createdAt: existing.createdAt,
        updatedAt: now,
      ).toMap(),
    );
  }

  @override
  Future<void> delete(String id) => _storage.deleteFriend(id);
}
