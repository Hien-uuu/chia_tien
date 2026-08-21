import 'package:chia_tien/domain/entities/group_entity.dart';

abstract class GroupRepository {
  Future<String> createGroup({
    required String title,
    String? categoryLabel,
  });

  Future<GroupEntity?> getGroupById(String id);

  Stream<List<GroupEntity>> watchAllGroups();

  Future<void> touchGroupUpdatedAt(String groupId, int updatedAt);
}

abstract class GroupMemberRepository {
  Future<List<GroupMemberEntity>> getMembersForGroup(String groupId);

  Stream<List<GroupMemberEntity>> watchMembersForGroup(String groupId);

  Future<void> addMemberFromFriend({
    required String groupId,
    required String friendId,
    required String displayName,
  });

  Stream<List<GroupInviteEntity>> watchInvitesForGroup(String groupId);

  Future<void> declineGroupInvite(String inviteId, int respondedAt);

  Future<Map<String, String>> friendNamesForInviteeIds(Set<String> friendIds);
}
