import 'dart:math' as math;

import 'package:chia_tien/core/constants/app_constants.dart';
import 'package:chia_tien/core/utils/split_equal.dart';
import 'package:chia_tien/data/formatting.dart';
import 'package:chia_tien/data/share/share_bundle.dart';
import 'package:chia_tien/domain/entities/expense_entity.dart';
import 'package:chia_tien/domain/entities/group_entity.dart';
import 'package:chia_tien/domain/repositories/ledger_repository.dart';

/// Đọc ledger từ [ShareBundle] in-memory (Máy B — read-only).
class BundleLedgerReader {
  BundleLedgerReader(this._bundle);

  final ShareBundle _bundle;

  List<GroupMemberEntity> get _members =>
      _bundle.members.map(GroupMemberEntity.fromMap).toList();

  List<ExpenseItemEntity> get _expenses => _bundle.expenseItems
      .map(ExpenseItemEntity.fromMap)
      .where((e) => e.tombstoneAt == null)
      .toList();

  String? resolveViewerMemberId(String? preferred) {
    if (preferred != null &&
        _members.any((m) => m.id == preferred && m.leftAt == null)) {
      return preferred;
    }
    final owner = _members.where((m) => m.role == AppConstants.roleOwner);
    if (owner.isNotEmpty) return owner.first.id;
    final active = _members.where((m) => m.leftAt == null);
    return active.isEmpty ? null : active.first.id;
  }

  List<ExpenseParticipantEntity> _parts(String expenseId) => _bundle
      .expenseParticipants
      .where((p) => p['expenseId'] == expenseId)
      .map(ExpenseParticipantEntity.fromMap)
      .toList();

  List<ExpensePayerEntity> _payers(String expenseId) => _bundle.expensePayers
      .where((p) => p['expenseId'] == expenseId)
      .map(ExpensePayerEntity.fromMap)
      .toList();

  void _accumulateShareAdvance(
    Map<String, int> share,
    Map<String, int> advance,
  ) {
    for (final ex in _expenses) {
      for (final py in _payers(ex.id)) {
        advance[py.memberId] = (advance[py.memberId] ?? 0) + py.amount;
      }
      final accepted = _parts(ex.id)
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
          share[p.memberId] = (share[p.memberId] ?? 0) + (p.shareAmount ?? 0);
        }
      }
    }
  }

  List<MemberNetEntry> computeMemberNets() {
    if (_bundle.computedMemberNets.isNotEmpty) {
      return _bundle.computedMemberNets
          .map(
            (m) => MemberNetEntry(
              memberId: m['memberId'] as String,
              displayName: m['displayName'] as String? ?? '',
              shareSum: m['shareSum'] as int? ?? 0,
              advanceSum: m['advanceSum'] as int? ?? 0,
            ),
          )
          .toList();
    }
    final share = <String, int>{};
    final advance = <String, int>{};
    _accumulateShareAdvance(share, advance);
    return _members
        .map(
          (m) => MemberNetEntry(
            memberId: m.id,
            displayName: m.displayName,
            shareSum: share[m.id] ?? 0,
            advanceSum: advance[m.id] ?? 0,
          ),
        )
        .toList();
  }

  Map<String, int> _netPerExpense(ExpenseItemEntity ex) {
    final share = <String, int>{};
    final advance = <String, int>{};
    for (final py in _payers(ex.id)) {
      advance[py.memberId] = (advance[py.memberId] ?? 0) + py.amount;
    }
    final accepted = _parts(ex.id)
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
          share[p.memberId] = (share[p.memberId] ?? 0) + (p.shareAmount ?? 0);
        }
      }
    }
    final ids = {...share.keys, ...advance.keys};
    return {for (final id in ids) id: (share[id] ?? 0) - (advance[id] ?? 0)};
  }

  GroupDetailLoaded loadGroupDetail(String viewerMemberId) {
    final viewer = resolveViewerMemberId(viewerMemberId);
    if (viewer == null) {
      throw StateError('Không xác định thành viên xem.');
    }
    return GroupDetailLoaded(
      title: _bundle.groupTitle,
      snapshot: _groupDetailSnapshot(viewer),
      expenses: _expenseRows(viewer),
      viewerMemberId: viewer,
    );
  }

  GroupDetailSnapshot _groupDetailSnapshot(String viewerMemberId) {
    var totalChi = 0;
    for (final ex in _expenses) {
      totalChi += ex.amountTotal;
    }
    var owe = 0;
    var lend = 0;
    var oweExp = 0;
    var lendExp = 0;
    for (final ex in _expenses) {
      final v = _netPerExpense(ex)[viewerMemberId] ?? 0;
      if (v > 0) {
        owe += v;
        oweExp++;
      } else if (v < 0) {
        lend += -v;
        lendExp++;
      }
    }
    final nets = computeMemberNets();
    final viewer = nets.where((e) => e.memberId == viewerMemberId).toList();
    final netTotal = viewer.isEmpty ? 0 : viewer.first.net;

    return GroupDetailSnapshot(
      groupTitle: _bundle.groupTitle,
      memberCount: _members.length,
      totalTripSpendVnd: totalChi,
      viewerNetVnd: netTotal,
      viewerOweVnd: owe,
      viewerLendVnd: lend,
      oweExpenseCount: oweExp,
      lendExpenseCount: lendExp,
    );
  }

  List<ExpenseListRowUi> _expenseRows(String viewerMemberId) {
    final byId = {for (final m in _members) m.id: m};
    final sorted = [..._expenses]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return sorted.map((ex) {
      final payers = _payers(ex.id);
      final net = _netPerExpense(ex);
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
      return ExpenseListRowUi(
        expenseId: ex.id,
        title: ex.title,
        subtitle:
            '${payerNames.isEmpty ? "—" : payerNames} trả • ${formatRelativeTime(ex.createdAt)}',
        amountLabel: formatVndShort(ex.amountTotal),
        statusText: statusText,
        statusColorArgb: color,
        isViewerPayer: payers.any((p) => p.memberId == viewerMemberId),
      );
    }).toList();
  }

  ExpenseDetailVm loadExpenseDetail(String expenseId, String viewerMemberId) {
    final viewer = resolveViewerMemberId(viewerMemberId);
    if (viewer == null) throw StateError('Không xác định thành viên xem.');
    final ex = _expenses.where((e) => e.id == expenseId).toList();
    if (ex.isEmpty) throw StateError('Không tìm thấy mục chi.');
    final item = ex.first;
    final byId = {for (final m in _members) m.id: m};
    final parts = _parts(item.id);
    final payers = _payers(item.id)..sort((a, b) => a.memberId.compareTo(b.memberId));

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
        : item.splitMode == 'equal'
            ? '${accepted.length} người · ${formatVndShort(splitEqual(item.amountTotal, accepted.length).firstOrNull ?? 0)} /người'
            : '${accepted.length} người · chia tùy chỉnh';

    final netMap = _netPerExpense(item);
    final memberNets = accepted
        .map(
          (p) => ExpenseMemberNetRowVm(
            memberId: p.memberId,
            displayName: byId[p.memberId]?.displayName ?? 'Thành viên',
            netVnd: netMap[p.memberId] ?? 0,
          ),
        )
        .toList();

    final cat = item.category?.trim();
    return ExpenseDetailVm(
      expenseId: item.id,
      groupId: _bundle.groupId,
      title: item.title,
      categoryLabel: (cat != null && cat.isNotEmpty) ? cat.toUpperCase() : 'CHI TIÊU',
      amountTotalVnd: item.amountTotal,
      splitSummaryLine: splitSummaryLine,
      splitMode: item.splitMode,
      acceptedCount: accepted.length,
      payers: payerRows,
      memberNets: memberNets,
      createdAtMs: item.createdAt,
      note: item.note,
      viewerMemberId: viewer,
    );
  }

  LeaderDashboardModel getLeaderDashboard() {
    final nets = computeMemberNets();
    final netById = {for (final n in nets) n.memberId: n.net};
    final confirmed = <String, int>{};
    for (final raw in _bundle.paymentsToLeader) {
      final p = PaymentToLeaderEntity.fromMap(raw);
      if (p.status != AppConstants.paymentConfirmed) continue;
      confirmed[p.payerMemberId] =
          (confirmed[p.payerMemberId] ?? 0) + p.amount;
    }
    final pendingRep = <String, int>{};
    for (final raw in _bundle.paymentsToLeader) {
      final p = PaymentToLeaderEntity.fromMap(raw);
      if (p.status != AppConstants.paymentReported) continue;
      pendingRep[p.payerMemberId] =
          (pendingRep[p.payerMemberId] ?? 0) + p.amount;
    }

    var totalChi = 0;
    for (final ex in _expenses) {
      totalChi += ex.amountTotal;
    }
    final share = <String, int>{};
    final advance = <String, int>{};
    _accumulateShareAdvance(share, advance);
    var totalThu = 0;
    for (final v in advance.values) {
      totalThu += v;
    }

    String initials(String name) {
      final parts = name.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
      if (parts.isEmpty) return '?';
      if (parts.length == 1) {
        final w = parts[0];
        return w.length >= 2 ? w.substring(0, 2).toUpperCase() : w.toUpperCase();
      }
      return (parts.first[0] + parts.last[0]).toUpperCase();
    }

    final unpaid = <CollectRowUi>[];
    final pending = <CollectRowUi>[];
    final done = <CollectRowUi>[];

    for (final m in _members) {
      final net = netById[m.id] ?? 0;
      if (net <= 0) continue;
      final paid = confirmed[m.id] ?? 0;
      final rem = math.max(0, net - paid);
      final hasPending = (pendingRep[m.id] ?? 0) > 0;
      final kind = rem <= 0
          ? CollectPaymentUiKind.done
          : hasPending
              ? CollectPaymentUiKind.pending
              : CollectPaymentUiKind.unpaid;
      final row = CollectRowUi(
        memberId: m.id,
        name: m.displayName,
        initials: initials(m.displayName),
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
    for (final m in _members) {
      final net = netById[m.id] ?? 0;
      if (net >= 0) continue;
      reimburseRows.add(
        ReimburseRowUi(
          memberId: m.id,
          name: m.displayName,
          initials: initials(m.displayName),
          amountVnd: -net,
          subtitle: 'Cần hoàn theo bảng net',
        ),
      );
    }

    return LeaderDashboardModel(
      balanceVnd: totalThu - totalChi,
      totalThuVnd: totalThu,
      totalChiVnd: totalChi,
      memberCount: _members.length,
      collectUnpaid: unpaid,
      collectPending: pending,
      collectDone: done,
      reimburseRows: reimburseRows,
    );
  }
}
