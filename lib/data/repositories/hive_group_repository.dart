import 'package:chia_tien/core/constants/app_constants.dart';
import 'package:chia_tien/data/datasources/local/hive_local_storage.dart';
import 'package:chia_tien/domain/entities/friend_entity.dart';
import 'package:chia_tien/domain/entities/group_entity.dart';
import 'package:chia_tien/domain/repositories/group_repository.dart';
import 'package:chia_tien/domain/repositories/profile_repository.dart';
import 'package:uuid/uuid.dart';

class HiveGroupRepository implements GroupRepository {
  HiveGroupRepository(this._storage, this._profile);

  final HiveLocalStorage _storage;
  final ProfileRepository _profile;
  static const _uuid = Uuid();

  @override
  Future<String> createGroup({
    required String title,
    String? categoryLabel,
  }) async {
    final name = title.trim().isEmpty ? 'Nhóm mới' : title.trim();
    final now = DateTime.now().millisecondsSinceEpoch;
    final gid = _uuid.v4();

    final profile = await _profile.getLocalProfile();
    final friendId = _storage.getMetadata(AppConstants.metadataLocalFriendId);
    final displayName = profile?.displayName ?? 'Bạn';

    final group = GroupEntity(
      id: gid,
      title: name,
      currencyCode: 'VND',
      category: categoryLabel,
      groupVersion: 0,
      needsSync: 0,
      createdAt: now,
      updatedAt: now,
    );
    await _storage.putGroup(group.toMap());

    final mid = _uuid.v4();
    final member = GroupMemberEntity(
      id: mid,
      groupId: gid,
      friendId: friendId,
      displayName: displayName,
      role: AppConstants.roleOwner,
      joinedAt: now,
      createdAt: now,
    );
    await _storage.putMember(member.toMap());

    await _storage.putGroup(
      group.copyWith(ownerMemberId: mid, updatedAt: now).toMap(),
    );
    return gid;
  }

  @override
  Future<GroupEntity?> getGroupById(String id) async {
    final map = _storage.getGroup(id);
    if (map == null) return null;
    return GroupEntity.fromMap(map);
  }

  @override
  Stream<List<GroupEntity>> watchAllGroups() {
    return _storage.watchGroups().map(
          (rows) => rows.map(GroupEntity.fromMap).toList(),
        );
  }

  @override
  Future<void> touchGroupUpdatedAt(String groupId, int updatedAt) async {
    final g = await getGroupById(groupId);
    if (g == null) return;
    await _storage.putGroup(g.copyWith(updatedAt: updatedAt).toMap());
  }
}

class HiveGroupMemberRepository implements GroupMemberRepository {
  HiveGroupMemberRepository(this._storage, this._groups);

  final HiveLocalStorage _storage;
  final GroupRepository _groups;
  static const _uuid = Uuid();

  @override
  Future<List<GroupMemberEntity>> getMembersForGroup(String groupId) async {
    return _storage
        .getMembersForGroup(groupId)
        .map(GroupMemberEntity.fromMap)
        .toList();
  }

  @override
  Stream<List<GroupMemberEntity>> watchMembersForGroup(String groupId) {
    return _storage.watchMembersForGroup(groupId).map(
          (rows) => rows.map(GroupMemberEntity.fromMap).toList(),
        );
  }

  @override
  Future<void> addMemberFromFriend({
    required String groupId,
    required String friendId,
    required String displayName,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final mid = _uuid.v4();
    final name = displayName.trim().isEmpty ? 'Bạn bè' : displayName.trim();
    await _storage.putMember(
      GroupMemberEntity(
        id: mid,
        groupId: groupId,
        friendId: friendId,
        displayName: name,
        role: AppConstants.roleMember,
        joinedAt: now,
        createdAt: now,
      ).toMap(),
    );
    await _groups.touchGroupUpdatedAt(groupId, now);
  }

  @override
  Stream<List<GroupInviteEntity>> watchInvitesForGroup(String groupId) {
    return _storage.watchGroupInvitesForGroup(groupId).map(
          (rows) => rows.map(GroupInviteEntity.fromMap).toList(),
        );
  }

  @override
  Future<void> declineGroupInvite(String inviteId, int respondedAt) async {
    final map = _storage.getGroupInvite(inviteId);
    if (map == null) return;
    final inv = GroupInviteEntity.fromMap(map);
    await _storage.putGroupInvite(
      GroupInviteEntity(
        id: inv.id,
        groupId: inv.groupId,
        inviterMemberId: inv.inviterMemberId,
        inviteeFriendId: inv.inviteeFriendId,
        status: 'declined',
        pendingSync: inv.pendingSync,
        createdAt: inv.createdAt,
        respondedAt: respondedAt,
      ).toMap(),
    );
  }

  @override
  Future<Map<String, String>> friendNamesForInviteeIds(Set<String> friendIds) async {
    final map = <String, String>{};
    for (final id in friendIds) {
      final f = _storage.getFriend(id);
      map[id] = f == null
          ? 'Bạn bè'
          : FriendEntity.fromMap(f).displayName;
    }
    return map;
  }
}
