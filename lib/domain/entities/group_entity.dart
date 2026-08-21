class GroupEntity {
  const GroupEntity({
    required this.id,
    required this.title,
    required this.currencyCode,
    this.category,
    this.ownerMemberId,
    required this.groupVersion,
    required this.needsSync,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String currencyCode;
  final String? category;
  final String? ownerMemberId;
  final int groupVersion;
  final int needsSync;
  final int createdAt;
  final int updatedAt;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'title': title,
        'currencyCode': currencyCode,
        'category': category,
        'ownerMemberId': ownerMemberId,
        'groupVersion': groupVersion,
        'needsSync': needsSync,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory GroupEntity.fromMap(Map<String, dynamic> m) => GroupEntity(
        id: m['id'] as String,
        title: m['title'] as String,
        currencyCode: m['currencyCode'] as String? ?? 'VND',
        category: m['category'] as String?,
        ownerMemberId: m['ownerMemberId'] as String?,
        groupVersion: m['groupVersion'] as int? ?? 0,
        needsSync: m['needsSync'] as int? ?? 0,
        createdAt: m['createdAt'] as int,
        updatedAt: m['updatedAt'] as int,
      );

  GroupEntity copyWith({
    String? title,
    String? ownerMemberId,
    int? groupVersion,
    int? needsSync,
    int? updatedAt,
  }) =>
      GroupEntity(
        id: id,
        title: title ?? this.title,
        currencyCode: currencyCode,
        category: category,
        ownerMemberId: ownerMemberId ?? this.ownerMemberId,
        groupVersion: groupVersion ?? this.groupVersion,
        needsSync: needsSync ?? this.needsSync,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}

class GroupMemberEntity {
  const GroupMemberEntity({
    required this.id,
    required this.groupId,
    this.friendId,
    required this.displayName,
    required this.role,
    required this.joinedAt,
    this.leftAt,
    this.leaveApprovedBy,
    required this.createdAt,
  });

  final String id;
  final String groupId;
  final String? friendId;
  final String displayName;
  final String role;
  final int joinedAt;
  final int? leftAt;
  final String? leaveApprovedBy;
  final int createdAt;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'groupId': groupId,
        'friendId': friendId,
        'displayName': displayName,
        'role': role,
        'joinedAt': joinedAt,
        'leftAt': leftAt,
        'leaveApprovedBy': leaveApprovedBy,
        'createdAt': createdAt,
      };

  factory GroupMemberEntity.fromMap(Map<String, dynamic> m) => GroupMemberEntity(
        id: m['id'] as String,
        groupId: m['groupId'] as String,
        friendId: m['friendId'] as String?,
        displayName: m['displayName'] as String,
        role: m['role'] as String,
        joinedAt: m['joinedAt'] as int,
        leftAt: m['leftAt'] as int?,
        leaveApprovedBy: m['leaveApprovedBy'] as String?,
        createdAt: m['createdAt'] as int,
      );
}

class GroupInviteEntity {
  const GroupInviteEntity({
    required this.id,
    required this.groupId,
    required this.inviterMemberId,
    required this.inviteeFriendId,
    required this.status,
    required this.pendingSync,
    required this.createdAt,
    this.respondedAt,
  });

  final String id;
  final String groupId;
  final String inviterMemberId;
  final String inviteeFriendId;
  final String status;
  final int pendingSync;
  final int createdAt;
  final int? respondedAt;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'groupId': groupId,
        'inviterMemberId': inviterMemberId,
        'inviteeFriendId': inviteeFriendId,
        'status': status,
        'pendingSync': pendingSync,
        'createdAt': createdAt,
        'respondedAt': respondedAt,
      };

  factory GroupInviteEntity.fromMap(Map<String, dynamic> m) => GroupInviteEntity(
        id: m['id'] as String,
        groupId: m['groupId'] as String,
        inviterMemberId: m['inviterMemberId'] as String,
        inviteeFriendId: m['inviteeFriendId'] as String,
        status: m['status'] as String,
        pendingSync: m['pendingSync'] as int? ?? 0,
        createdAt: m['createdAt'] as int,
        respondedAt: m['respondedAt'] as int?,
      );
}
