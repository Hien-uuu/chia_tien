class LocalProfileEntity {
  const LocalProfileEntity({
    required this.id,
    required this.displayName,
    this.avatarUri,
    this.deviceLabel,
    this.phone,
    this.email,
    this.qrNoteUri,
    required this.updatedAt,
  });

  final String id;
  final String displayName;
  final String? avatarUri;
  final String? deviceLabel;
  final String? phone;
  final String? email;
  final String? qrNoteUri;
  final int updatedAt;

  bool get isComplete {
    final name = displayName.trim();
    return name.isNotEmpty && name != 'Bạn';
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'displayName': displayName,
        'avatarUri': avatarUri,
        'deviceLabel': deviceLabel,
        'phone': phone,
        'email': email,
        'qrNoteUri': qrNoteUri,
        'updatedAt': updatedAt,
      };

  factory LocalProfileEntity.fromMap(Map<String, dynamic> m) => LocalProfileEntity(
        id: m['id'] as String,
        displayName: m['displayName'] as String,
        avatarUri: m['avatarUri'] as String?,
        deviceLabel: m['deviceLabel'] as String?,
        phone: m['phone'] as String?,
        email: m['email'] as String?,
        qrNoteUri: m['qrNoteUri'] as String?,
        updatedAt: m['updatedAt'] as int,
      );
}

class FriendEntity {
  const FriendEntity({
    required this.id,
    required this.displayName,
    this.phone,
    this.email,
    this.avatarUri,
    this.qrNoteUri,
    this.peerPublicId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String displayName;
  final String? phone;
  final String? email;
  final String? avatarUri;
  final String? qrNoteUri;
  final String? peerPublicId;
  final int createdAt;
  final int updatedAt;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'displayName': displayName,
        'phone': phone,
        'email': email,
        'avatarUri': avatarUri,
        'qrNoteUri': qrNoteUri,
        'peerPublicId': peerPublicId,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory FriendEntity.fromMap(Map<String, dynamic> m) => FriendEntity(
        id: m['id'] as String,
        displayName: m['displayName'] as String,
        phone: m['phone'] as String?,
        email: m['email'] as String?,
        avatarUri: m['avatarUri'] as String?,
        qrNoteUri: m['qrNoteUri'] as String?,
        peerPublicId: m['peerPublicId'] as String?,
        createdAt: m['createdAt'] as int,
        updatedAt: m['updatedAt'] as int,
      );
}

class FriendInviteEntity {
  const FriendInviteEntity({
    required this.id,
    required this.fromPeerPublicId,
    required this.toPeerPublicId,
    required this.fromDisplayName,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String fromPeerPublicId;
  final String toPeerPublicId;
  final String fromDisplayName;
  final String status;
  final int createdAt;
  final int updatedAt;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'fromPeerPublicId': fromPeerPublicId,
        'toPeerPublicId': toPeerPublicId,
        'fromDisplayName': fromDisplayName,
        'status': status,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory FriendInviteEntity.fromMap(Map<String, dynamic> m) => FriendInviteEntity(
        id: m['id'] as String,
        fromPeerPublicId: m['fromPeerPublicId'] as String,
        toPeerPublicId: m['toPeerPublicId'] as String,
        fromDisplayName: m['fromDisplayName'] as String,
        status: m['status'] as String,
        createdAt: m['createdAt'] as int,
        updatedAt: m['updatedAt'] as int,
      );
}
