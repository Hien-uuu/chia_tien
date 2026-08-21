import 'package:chia_tien/core/device/device_identity.dart';
import 'package:chia_tien/domain/entities/friend_entity.dart';

abstract class FriendInviteRepository {
  Future<String> createOutgoingInvite({
    required String toPeerPublicId,
    required String fromDisplayName,
  });

  Future<void> ensureIncomingFromScan(InviteQrParts parts);
  Future<String> acceptInvite(String inviteId);
  Future<void> declineInvite(String inviteId);
  Future<void> applyInviteAck(InviteAckQrParts parts);
  Stream<List<FriendInviteEntity>> watchIncomingOpen();
  Stream<int> watchIncomingOpenCount();
}
