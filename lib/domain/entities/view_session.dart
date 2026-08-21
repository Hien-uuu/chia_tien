/// Phiên xem read-only (Máy B) — cache snapshot từ chủ.
class ViewSession {
  const ViewSession({
    required this.snapshotId,
    required this.groupId,
    required this.groupTitle,
    required this.exportedAt,
    required this.hostDisplayName,
    required this.groupVersion,
    required this.bundleFilePath,
    this.viewerMemberId,
  });

  final String snapshotId;
  final String groupId;
  final String groupTitle;
  final DateTime exportedAt;
  final String hostDisplayName;
  final int groupVersion;
  final String bundleFilePath;
  final String? viewerMemberId;

  bool get readOnly => true;

  ViewSession copyWith({String? viewerMemberId}) => ViewSession(
        snapshotId: snapshotId,
        groupId: groupId,
        groupTitle: groupTitle,
        exportedAt: exportedAt,
        hostDisplayName: hostDisplayName,
        groupVersion: groupVersion,
        bundleFilePath: bundleFilePath,
        viewerMemberId: viewerMemberId ?? this.viewerMemberId,
      );

  Map<String, dynamic> toIndexJson() => <String, dynamic>{
        'snapshotId': snapshotId,
        'groupId': groupId,
        'groupTitle': groupTitle,
        'exportedAt': exportedAt.toUtc().toIso8601String(),
        'hostDisplayName': hostDisplayName,
        'groupVersion': groupVersion,
        'bundleFilePath': bundleFilePath,
        'viewerMemberId': viewerMemberId,
      };

  factory ViewSession.fromIndexJson(Map<String, dynamic> json) => ViewSession(
        snapshotId: json['snapshotId'] as String,
        groupId: json['groupId'] as String,
        groupTitle: json['groupTitle'] as String,
        exportedAt: DateTime.parse(json['exportedAt'] as String),
        hostDisplayName: json['hostDisplayName'] as String? ?? '',
        groupVersion: json['groupVersion'] as int? ?? 0,
        bundleFilePath: json['bundleFilePath'] as String,
        viewerMemberId: json['viewerMemberId'] as String?,
      );
}
