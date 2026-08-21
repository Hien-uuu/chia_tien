import 'dart:math' as math;

import 'package:chia_tien/core/constants/app_constants.dart';
import 'package:chia_tien/core/utils/split_equal.dart';
import 'package:chia_tien/data/datasources/local/hive_local_storage.dart';
import 'package:chia_tien/data/formatting.dart';
import 'package:chia_tien/data/models/ledger_models.dart';
import 'package:chia_tien/domain/entities/expense_entity.dart';
import 'package:chia_tien/domain/entities/group_entity.dart';
import 'package:chia_tien/domain/repositories/ledger_repository.dart';

class HiveLedgerRepository implements LedgerRepository {
  HiveLedgerRepository(this._storage);

  final HiveLocalStorage _storage;

  @override
  Future<String?> getGroupTitle(String groupId) async {
    final g = _storage.getGroup(groupId);
    return g == null ? null : GroupEntity.fromMap(g).title;
  }

  @override
  Future<String?> getLocalFriendId() =>
      Future.value(_storage.getMetadata(AppConstants.metadataLocalFriendId));

  @override
  Future<GroupDetailLoaded> loadGroupDetail(String groupId) async {
    final viewer = await resolveViewerMemberId(groupId);
    if (viewer == null) {
      throw StateError('Không xác định được thành viên (viewer) cho nhóm.');
    }
    final title = await getGroupTitle(groupId) ?? 'Nhóm';
    final snapshot = await getGroupDetailSnapshot(
      groupId: groupId,
      viewerMemberId: viewer,
    );
    final expenses = await getExpenseRows(
      groupId: groupId,
      viewerMemberId: viewer,
    );
    return GroupDetailLoaded(
      title: title,
      snapshot: snapshot,
      expenses: expenses,
      viewerMemberId: viewer,
    );
  }

  @override
  Future<String?> resolveViewerMemberId(String groupId) async {
    final fid = await getLocalFriendId();
    final members = _storage
        .getMembersForGroup(groupId)
        .map(GroupMemberEntity.fromMap)
        .toList();
    if (fid != null) {
      final m = members.where((e) => e.friendId == fid).toList();
      if (m.isNotEmpty) return m.first.id;
    }
    final owner = members.where((e) => e.role == AppConstants.roleOwner).toList();
    if (owner.isNotEmpty) return owner.first.id;
    return members.isEmpty ? null : members.first.id;
  }

  List<ExpenseItemEntity> _activeExpenses(String groupId) {
    return _storage
        .getExpensesForGroup(groupId)
        .map(ExpenseItemEntity.fromMap)
        .where((e) => e.tombstoneAt == null)
        .toList();
  }

  void _accumulateShareAdvance(
    String groupId,
    Map<String, int> share,
    Map<String, int> advance,
  ) {
    final expenses = _activeExpenses(groupId);
    for (final ex in expenses) {
      final parts = _storage
          .getParticipantsForExpense(ex.id)
          .map(ExpenseParticipantEntity.fromMap)
          .toList();
      final payers = _storage
          .getPayersForExpense(ex.id)
          .map(ExpensePayerEntity.fromMap)
          .toList();

      for (final py in payers) {
        advance[py.memberId] = (advance[py.memberId] ?? 0) + py.amount;
      }

      final accepted = parts
          .where((p) => p.acceptance == AppConstants.acceptanceAccepted)
          .toList()
        ..sort((a, b) => a.id.compareTo(b.id));
      if (accepted.isEmpty) continue;

      if (ex.splitMode == 'equal') {
        final shares = splitEqual(ex.amountTotal, accepted.length);
        for (var i = 0; i < accepted.length; i++) {
          final mid = accepted[i].memberId;
          share[mid] = (share[mid] ?? 0) + shares[i];
        }
      } else {
        for (final p in accepted) {
          final mid = p.memberId;
          share[mid] = (share[mid] ?? 0) + (p.shareAmount ?? 0);
        }
      }
    }
  }

  @override
  Future<List<MemberNetEntry>> computeMemberNets(String groupId) async {
    final members = _storage
        .getMembersForGroup(groupId)
        .map(GroupMemberEntity.fromMap)
        .toList();
    final share = <String, int>{};
    final advance = <String, int>{};
    _accumulateShareAdvance(groupId, share, advance);

    return members
        .map((m) => MemberNetEntry(
              memberId: m.id,
              displayName: m.displayName,
              shareSum: share[m.id] ?? 0,
              advanceSum: advance[m.id] ?? 0,
            ))
        .toList();
  }

  @override
  Future<bool> memberMayRequestLeaveOrdinary({
    required String groupId,
    required String memberId,
  }) async {
    final exIds = _storage
        .getExpensesForGroup(groupId)
        .map((e) => e['id'] as String)
        .toList();
    if (exIds.isEmpty) return true;

    final parts = _storage.getParticipantsForMember(memberId);
    if (parts.any((p) => exIds.contains(p['expenseId']))) return false;

    final pays = _storage.getPayersForMember(memberId);
    return !pays.any((p) => exIds.contains(p['expenseId']));
  }

  Map<String, int> _confirmedPaidByMember(String groupId) {
    final map = <String, int>{};
    for (final raw in _storage.getPaymentsForGroup(groupId)) {
      final p = PaymentToLeaderEntity.fromMap(raw);
      if (p.status != AppConstants.paymentConfirmed) continue;
      map[p.payerMemberId] = (map[p.payerMemberId] ?? 0) + p.amount;
    }
    return map;
  }

  Map<String, int> _reportedPendingByMember(String groupId) {
    final map = <String, int>{};
    for (final raw in _storage.getPaymentsForGroup(groupId)) {
      final p = PaymentToLeaderEntity.fromMap(raw);
      if (p.status != AppConstants.paymentReported) continue;
      map[p.payerMemberId] = (map[p.payerMemberId] ?? 0) + p.amount;
    }
    return map;
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final w = parts[0];
      return w.length >= 2 ? w.substring(0, 2).toUpperCase() : w.toUpperCase();
    }
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Future<LeaderDashboardModel> getLeaderDashboard(String groupId) async {
    final members = _storage
        .getMembersForGroup(groupId)
        .map(GroupMemberEntity.fromMap)
        .toList();
    final nets = await computeMemberNets(groupId);
    final netById = {for (final n in nets) n.memberId: n.net};
    final confirmed = _confirmedPaidByMember(groupId);
    final pendingRep = _reportedPendingByMember(groupId);

    var totalChi = 0;
    for (final ex in _activeExpenses(groupId)) {
      totalChi += ex.amountTotal;
    }
    final share = <String, int>{};
    final advance = <String, int>{};
    _accumulateShareAdvance(groupId, share, advance);
    var totalThu = 0;
    for (final v in advance.values) {
      totalThu += v;
    }

    final balance = totalThu - totalChi;
    final unpaid = <CollectRowUi>[];
    final pending = <CollectRowUi>[];
    final done = <CollectRowUi>[];

    for (final m in members) {
      final nid = m.id;
      final net = netById[nid] ?? 0;
      if (net <= 0) continue;
      final paid = confirmed[nid] ?? 0;
      final rem = math.max(0, net - paid);
      final hasPending = (pendingRep[nid] ?? 0) > 0;

      final kind = rem <= 0
          ? CollectPaymentUiKind.done
          : hasPending
              ? CollectPaymentUiKind.pending
              : CollectPaymentUiKind.unpaid;

      final row = CollectRowUi(
        memberId: nid,
        name: m.displayName,
        initials: _initials(m.displayName),
        amountVnd: rem > 0 ? rem : net,
        kind: kind,
      );
      switch (kind) {
        case CollectPaymentUiKind.unpaid:
          unpaid.add(row);
        case CollectPaymentUiKind.pending:
          pending.add(row);
        case CollectPaymentUiKind.done:
          done.add(row);
      }
    }

    final reimburseRows = <ReimburseRowUi>[];
    for (final m in members) {
      final net = netById[m.id] ?? 0;
      if (net >= 0) continue;
      reimburseRows.add(
        ReimburseRowUi(
          memberId: m.id,
          name: m.displayName,
          initials: _initials(m.displayName),
          amountVnd: -net,
          subtitle: 'Cần hoàn theo bảng net',
        ),
      );
    }

    return LeaderDashboardModel(
      balanceVnd: balance,
      totalThuVnd: totalThu,
      totalChiVnd: totalChi,
      memberCount: members.length,
      collectUnpaid: unpaid,
      collectPending: pending,
      collectDone: done,
      reimburseRows: reimburseRows,
    );
  }

  Map<String, int> _netPerExpense(
    ExpenseItemEntity ex,
    List<ExpenseParticipantEntity> parts,
    List<ExpensePayerEntity> payers,
  ) {
    final share = <String, int>{};
    final advance = <String, int>{};
    for (final py in payers) {
      advance[py.memberId] = (advance[py.memberId] ?? 0) + py.amount;
    }
    final accepted = parts
        .where((p) => p.acceptance == AppConstants.acceptanceAccepted)
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    if (accepted.isNotEmpty) {
      if (ex.splitMode == 'equal') {
        final shares = splitEqual(ex.amountTotal, accepted.length);
        for (var i = 0; i < accepted.length; i++) {
          final mid = accepted[i].memberId;
          share[mid] = (share[mid] ?? 0) + shares[i];
        }
      } else {
        for (final p in accepted) {
          final mid = p.memberId;
          share[mid] = (share[mid] ?? 0) + (p.shareAmount ?? 0);
        }
      }
    }
    final ids = {...share.keys, ...advance.keys};
    return {for (final id in ids) id: (share[id] ?? 0) - (advance[id] ?? 0)};
  }

  @override
  Future<GroupDetailSnapshot> getGroupDetailSnapshot({
    required String groupId,
    required String viewerMemberId,
  }) async {
    final g = _storage.getGroup(groupId);
    final title = g == null ? 'Nhóm' : GroupEntity.fromMap(g).title;
    final members = _storage.getMembersForGroup(groupId);
    var totalChi = 0;
    final expenses = _activeExpenses(groupId);
    for (final ex in expenses) {
      totalChi += ex.amountTotal;
    }
    var owe = 0;
    var lend = 0;
    var oweExp = 0;
    var lendExp = 0;
    for (final ex in expenses) {
      final parts = _storage
          .getParticipantsForExpense(ex.id)
          .map(ExpenseParticipantEntity.fromMap)
          .toList();
      final payers = _storage
          .getPayersForExpense(ex.id)
          .map(ExpensePayerEntity.fromMap)
          .toList();
      final net = _netPerExpense(ex, parts, payers);
      final v = net[viewerMemberId] ?? 0;
      if (v > 0) {
        owe += v;
        oweExp++;
      } else if (v < 0) {
        lend += -v;
        lendExp++;
      }
    }
    final nets = await computeMemberNets(groupId);
    final viewer = nets.where((e) => e.memberId == viewerMemberId).toList();
    final netTotal = viewer.isEmpty ? 0 : viewer.first.net;

    return GroupDetailSnapshot(
      groupTitle: title,
      memberCount: members.length,
      totalTripSpendVnd: totalChi,
      viewerNetVnd: netTotal,
      viewerOweVnd: owe,
      viewerLendVnd: lend,
      oweExpenseCount: oweExp,
      lendExpenseCount: lendExp,
    );
  }

  @override
  Future<List<ExpenseListRowUi>> getExpenseRows({
    required String groupId,
    required String viewerMemberId,
  }) async {
    final members = _storage
        .getMembersForGroup(groupId)
        .map(GroupMemberEntity.fromMap)
        .toList();
    final byId = {for (final m in members) m.id: m};
    final expenses = _activeExpenses(groupId)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final out = <ExpenseListRowUi>[];
    for (final ex in expenses) {
      final parts = _storage
          .getParticipantsForExpense(ex.id)
          .map(ExpenseParticipantEntity.fromMap)
          .toList();
      final payers = _storage
          .getPayersForExpense(ex.id)
          .map(ExpensePayerEntity.fromMap)
          .toList();
      final net = _netPerExpense(ex, parts, payers);
      final v = net[viewerMemberId] ?? 0;
      late final String statusText;
      late final int color;
      if (v > 0) {
        statusText = 'Bạn nợ\n${formatVndShort(v)}';
        color = 0xFFBA1A1A;
      } else if (v < 0) {
        statusText = 'Bạn cho mượn\n${formatVndShort(-v)}';
        color = 0xFF006E2F;
      } else {
        statusText = 'Không liên\nquan';
        color = 0xFF464555;
      }
      final payerNames =
          payers.map((p) => byId[p.memberId]?.displayName ?? '?').join(', ');
      final isViewerPayer = payers.any((p) => p.memberId == viewerMemberId);
      out.add(
        ExpenseListRowUi(
          expenseId: ex.id,
          title: ex.title,
          subtitle:
              '${payerNames.isEmpty ? "—" : payerNames} trả • ${formatRelativeTime(ex.createdAt)}',
          amountLabel: formatVndShort(ex.amountTotal),
          statusText: statusText,
          statusColorArgb: color,
          isViewerPayer: isViewerPayer,
        ),
      );
    }
    return out;
  }

  @override
  Future<ExpenseDetailVm> loadExpenseDetail({
    required String groupId,
    required String expenseId,
  }) async {
    final viewer = await resolveViewerMemberId(groupId);
    if (viewer == null) {
      throw StateError('Không xác định được thành viên (viewer) cho nhóm.');
    }
    final raw = _storage.getExpense(expenseId);
    if (raw == null) throw StateError('Không tìm thấy mục chi.');
    final ex = ExpenseItemEntity.fromMap(raw);
    if (ex.groupId != groupId) throw StateError('Không tìm thấy mục chi.');
    if (ex.tombstoneAt != null) throw StateError('Mục chi đã bị xóa.');

    final members = _storage
        .getMembersForGroup(groupId)
        .map(GroupMemberEntity.fromMap)
        .toList();
    final byId = {for (final m in members) m.id: m};

    final parts = _storage
        .getParticipantsForExpense(ex.id)
        .map(ExpenseParticipantEntity.fromMap)
        .toList();
    final payers = _storage
        .getPayersForExpense(ex.id)
        .map(ExpensePayerEntity.fromMap)
        .toList()
      ..sort((a, b) => a.memberId.compareTo(b.memberId));

    final payerRows = payers
        .map(
          (p) => ExpensePayerRowVm(
            memberId: p.memberId,
            displayName: byId[p.memberId]?.displayName ?? 'Thành viên',
            amountVnd: p.amount,
          ),
        )
        .toList();

    final accepted = parts
        .where((p) => p.acceptance == AppConstants.acceptanceAccepted)
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));

    final splitSummaryLine = accepted.isEmpty
        ? 'Chưa có ai chấp nhận chia'
        : ex.splitMode == 'equal'
            ? '${accepted.length} người · ${formatVndShort(splitEqual(ex.amountTotal, accepted.length).firstOrNull ?? 0)} /người'
            : '${accepted.length} người · chia tùy chỉnh';

    final netMap = _netPerExpense(ex, parts, payers);
    final memberNets = accepted
        .map(
          (p) => ExpenseMemberNetRowVm(
            memberId: p.memberId,
            displayName: byId[p.memberId]?.displayName ?? 'Thành viên',
            netVnd: netMap[p.memberId] ?? 0,
          ),
        )
        .toList();

    final cat = ex.category?.trim();
    return ExpenseDetailVm(
      expenseId: ex.id,
      groupId: groupId,
      title: ex.title,
      categoryLabel: (cat != null && cat.isNotEmpty) ? cat.toUpperCase() : 'CHI TIÊU',
      amountTotalVnd: ex.amountTotal,
      splitSummaryLine: splitSummaryLine,
      splitMode: ex.splitMode,
      acceptedCount: accepted.length,
      payers: payerRows,
      memberNets: memberNets,
      createdAtMs: ex.createdAt,
      note: ex.note,
      viewerMemberId: viewer,
    );
  }

  bool _hasOutstandingDebt(List<MemberNetEntry> nets, Map<String, int> confirmed) {
    for (final n in nets) {
      final net = n.net;
      if (net == 0) continue;
      if (net > 0) {
        if (net - (confirmed[n.memberId] ?? 0) > 0) return true;
      } else {
        return true;
      }
    }
    return false;
  }

  @override
  Stream<List<GroupListRowVm>> watchGroupListRows() {
    return _storage.watchGroups().asyncMap((groups) async {
      final rows = <GroupListRowVm>[];
      for (final raw in groups) {
        final g = GroupEntity.fromMap(raw);
        final nets = await computeMemberNets(g.id);
        final confirmed = _confirmedPaidByMember(g.id);
        final debt = _hasOutstandingDebt(nets, confirmed);
        var totalChi = 0;
        for (final ex in _activeExpenses(g.id)) {
          totalChi += ex.amountTotal;
        }
        late final GroupListTagKind tag;
        late final String amountLine;
        late final int amountArgb;
        late final String pillText;
        late final int pillBg;
        late final int pillFg;
        if (debt) {
          tag = GroupListTagKind.collect;
          amountLine = formatVndShort(
            nets.map((e) => e.net).where((n) => n > 0).fold(0, (a, b) => a + b),
          );
          amountArgb = 0xFF006E2F;
          pillText = 'Còn khoản';
          pillBg = 0x336BFF8F;
          pillFg = 0xFF007432;
        } else if (totalChi == 0) {
          tag = GroupListTagKind.balanced;
          amountLine = '0';
          amountArgb = 0xFF464555;
          pillText = 'Chưa có chi';
          pillBg = 0xFFE7E8E9;
          pillFg = 0xFF464555;
        } else {
          tag = GroupListTagKind.settled;
          amountLine = formatVndShort(totalChi);
          amountArgb = 0xFFBA1A1A;
          pillText = 'Đã tất toán';
          pillBg = 0x33FF383C;
          pillFg = 0xFFBA1A1A;
        }
        final n = _storage.getMembersForGroup(g.id).length;
        rows.add(
          GroupListRowVm(
            groupId: g.id,
            title: g.title,
            subtitle: formatRelativeTime(g.updatedAt),
            tagKind: tag,
            amountLine: amountLine,
            pillText: pillText,
            pillBgArgb: pillBg,
            pillTextArgb: pillFg,
            amountArgb: amountArgb,
            avatarCircles: n >= 3 ? 3 : n,
            badgePlus: n > 3 ? n - 3 : 0,
            updatedAtMs: g.updatedAt,
          ),
        );
      }
      rows.sort((a, b) => b.updatedAtMs.compareTo(a.updatedAtMs));
      return rows;
    });
  }

  @override
  Future<List<ReimbursementListItemVm>> getTreasurerReimbursementsVm(
    String groupId,
  ) async {
    final rows = _storage
        .getReimbursementsForGroup(groupId)
        .map((r) => TreasurerReimbursementEntity.fromMap(r))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final members = _storage
        .getMembersForGroup(groupId)
        .map(GroupMemberEntity.fromMap)
        .toList();
    final byId = {for (final m in members) m.id: m};
    return rows.map((r) {
      final name = byId[r.payerMemberId]?.displayName ?? 'Thành viên';
      late final String statusLabel;
      late final String badge;
      late final ReimbursementUiStatus st;
      switch (r.status) {
        case 'confirmed':
        case 'done':
          statusLabel = 'PAYER ĐÃ NHẬN';
          badge = 'THÀNH CÔNG';
          st = ReimbursementUiStatus.done;
        case 'pending':
        case 'transferred':
          statusLabel = 'ĐÃ CHUYỂN';
          badge = 'CHỜ XÁC NHẬN';
          st = ReimbursementUiStatus.pending;
        default:
          statusLabel = 'CHƯA CHUYỂN';
          badge = 'CHUYỂN NGAY';
          st = ReimbursementUiStatus.unpaid;
      }
      return ReimbursementListItemVm(
        name: name,
        amountVnd: r.amount,
        amountLabel: formatVnd(r.amount),
        statusLabel: statusLabel,
        statusBadge: badge,
        status: st,
      );
    }).toList();
  }
}
