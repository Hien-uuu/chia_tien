import 'package:chia_tien/core/device/device_identity.dart';
import 'package:chia_tien/data/datasources/local/hive_local_storage.dart';
import 'package:chia_tien/data/models/ledger_models.dart';
import 'package:chia_tien/domain/entities/expense_entity.dart';
import 'package:chia_tien/domain/entities/group_entity.dart';
import 'package:chia_tien/domain/repositories/ledger_repository.dart';
import 'package:chia_tien/domain/repositories/profile_repository.dart';

class ShareManifest {
  const ShareManifest({
    required this.bundleVersion,
    required this.groupId,
    required this.groupTitle,
    required this.groupVersion,
    required this.exportedAt,
    required this.hostDisplayName,
    required this.currencyCode,
  });

  final int bundleVersion;
  final String groupId;
  final String groupTitle;
  final int groupVersion;
  final DateTime exportedAt;
  final String hostDisplayName;
  final String currencyCode;

  static const readOnly = true;

  factory ShareManifest.fromJson(Map<String, dynamic> json) => ShareManifest(
        bundleVersion: json['v'] as int? ?? 1,
        groupId: json['groupId'] as String,
        groupTitle: json['groupTitle'] as String,
        groupVersion: json['groupVersion'] as int? ?? 0,
        exportedAt: DateTime.parse(json['exportedAt'] as String),
        hostDisplayName: json['hostDisplayName'] as String? ?? '',
        currencyCode: json['currencyCode'] as String? ?? 'VND',
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'v': bundleVersion,
        'groupId': groupId,
        'groupTitle': groupTitle,
        'groupVersion': groupVersion,
        'exportedAt': exportedAt.toUtc().toIso8601String(),
        'hostDisplayName': hostDisplayName,
        'readOnly': readOnly,
        'currencyCode': currencyCode,
      };
}

class ShareBundle {
  const ShareBundle({
    required this.bundleVersion,
    required this.exportedAt,
    required this.exportedBy,
    required this.group,
    required this.members,
    required this.expenseItems,
    required this.expenseParticipants,
    required this.expensePayers,
    required this.paymentsToLeader,
    required this.treasurerReimbursements,
    this.computedMemberNets = const [],
  });

  static const int currentVersion = 1;
  static const bool readOnly = true;

  final int bundleVersion;
  final DateTime exportedAt;
  final Map<String, dynamic> exportedBy;
  final Map<String, dynamic> group;
  final List<Map<String, dynamic>> members;
  final List<Map<String, dynamic>> expenseItems;
  final List<Map<String, dynamic>> expenseParticipants;
  final List<Map<String, dynamic>> expensePayers;
  final List<Map<String, dynamic>> paymentsToLeader;
  final List<Map<String, dynamic>> treasurerReimbursements;
  final List<Map<String, dynamic>> computedMemberNets;

  String get groupId => group['id'] as String;
  String get groupTitle => group['title'] as String? ?? '';
  int get groupVersion => group['groupVersion'] as int? ?? 0;

  ShareManifest toManifest() => ShareManifest(
        bundleVersion: bundleVersion,
        groupId: groupId,
        groupTitle: groupTitle,
        groupVersion: groupVersion,
        exportedAt: exportedAt,
        hostDisplayName: exportedBy['displayName'] as String? ?? '',
        currencyCode: group['currencyCode'] as String? ?? 'VND',
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'bundleVersion': bundleVersion,
        'exportedAt': exportedAt.toUtc().toIso8601String(),
        'exportedBy': exportedBy,
        'readOnly': readOnly,
        'group': group,
        'members': members,
        'expenseItems': expenseItems,
        'expenseParticipants': expenseParticipants,
        'expensePayers': expensePayers,
        'paymentsToLeader': paymentsToLeader,
        'treasurerReimbursements': treasurerReimbursements,
        if (computedMemberNets.isNotEmpty)
          'computed': <String, dynamic>{'memberNets': computedMemberNets},
      };

  factory ShareBundle.fromJson(Map<String, dynamic> json) {
    final computed = json['computed'] as Map<String, dynamic>?;
    return ShareBundle(
      bundleVersion: json['bundleVersion'] as int? ?? 1,
      exportedAt: DateTime.parse(json['exportedAt'] as String),
      exportedBy: Map<String, dynamic>.from(json['exportedBy'] as Map),
      group: Map<String, dynamic>.from(json['group'] as Map),
      members: _listMaps(json['members']),
      expenseItems: _listMaps(json['expenseItems']),
      expenseParticipants: _listMaps(json['expenseParticipants']),
      expensePayers: _listMaps(json['expensePayers']),
      paymentsToLeader: _listMaps(json['paymentsToLeader']),
      treasurerReimbursements: _listMaps(json['treasurerReimbursements']),
      computedMemberNets:
          computed == null ? const [] : _listMaps(computed['memberNets']),
    );
  }

  static List<Map<String, dynamic>> _listMaps(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static Future<ShareBundle> build({
    required HiveLocalStorage storage,
    required String groupId,
    LedgerRepository? ledger,
    ProfileRepository? profile,
    String? hostDisplayName,
  }) async {
    final raw = storage.getGroup(groupId);
    if (raw == null) throw StateError('Không tìm thấy nhóm $groupId');
    final g = GroupEntity.fromMap(raw);

    final deviceId = await DeviceIdentity.getOrCreatePublicId(storage);
    final prof = await profile?.getLocalProfile();
    final displayName = hostDisplayName ?? prof?.displayName ?? 'Chủ nhóm';

    final members = storage.getMembersForGroup(groupId);
    final expenses = storage
        .getExpensesForGroup(groupId)
        .map(ExpenseItemEntity.fromMap)
        .where((e) => e.tombstoneAt == null)
        .map((e) => e.toMap())
        .toList();

    final expenseIds = expenses.map((e) => e['id'] as String).toList();
    final allParticipants = <Map<String, dynamic>>[];
    final allPayers = <Map<String, dynamic>>[];
    for (final eid in expenseIds) {
      allParticipants.addAll(storage.getParticipantsForExpense(eid));
      allPayers.addAll(storage.getPayersForExpense(eid));
    }

    List<Map<String, dynamic>> memberNets = const [];
    if (ledger != null) {
      final nets = await ledger.computeMemberNets(groupId);
      memberNets = nets
          .map(
            (e) => <String, dynamic>{
              'memberId': e.memberId,
              'displayName': e.displayName,
              'shareSum': e.shareSum,
              'advanceSum': e.advanceSum,
              'net': e.net,
            },
          )
          .toList();
    }

    return ShareBundle(
      bundleVersion: currentVersion,
      exportedAt: DateTime.now().toUtc(),
      exportedBy: <String, dynamic>{
        'devicePublicId': deviceId,
        'displayName': displayName,
      },
      group: g.toMap(),
      members: members,
      expenseItems: expenses,
      expenseParticipants: allParticipants,
      expensePayers: allPayers,
      paymentsToLeader: storage.getPaymentsForGroup(groupId),
      treasurerReimbursements: storage.getReimbursementsForGroup(groupId),
      computedMemberNets: memberNets,
    );
  }
}
