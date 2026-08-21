import 'package:chia_tien/domain/entities/friend_entity.dart';

abstract class FriendRepository {
  Future<List<FriendEntity>> getAll();
  Stream<List<FriendEntity>> watchAll();
  Future<FriendEntity?> getById(String id);
  Future<String> create({
    required String displayName,
    String? phone,
    String? email,
    String? peerPublicId,
    String? qrNoteUri,
  });
  Future<FriendEntity?> findByPeerPublicId(String peerPublicId);
  Future<void> update(
    String id, {
    String? displayName,
    String? phone,
    String? email,
  });
  Future<void> delete(String id);
}
