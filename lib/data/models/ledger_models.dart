import 'package:flutter/foundation.dart';

/// net_i = share_i − advance_i (spec 7.4.2).
@immutable
class MemberNetEntry {
  const MemberNetEntry({
    required this.memberId,
    required this.displayName,
    required this.shareSum,
    required this.advanceSum,
  });

  final String memberId;
  final String displayName;
  final int shareSum;
  final int advanceSum;

  int get net => shareSum - advanceSum;
}

enum CollectPaymentUiKind { unpaid, pending, done }

@immutable
class CollectRowUi {
  const CollectRowUi({
    required this.memberId,
    required this.name,
    required this.initials,
    required this.amountVnd,
    required this.kind,
  });

  final String memberId;
  final String name;
  final String initials;
  final int amountVnd;
  final CollectPaymentUiKind kind;
}

@immutable
class ReimburseRowUi {
  const ReimburseRowUi({
    required this.memberId,
    required this.name,
    required this.initials,
    required this.amountVnd,
    required this.subtitle,
  });

  final String memberId;
  final String name;
  final String initials;
  final int amountVnd;
  final String subtitle;
}

/// Thẻ tổng hợp trưởng nhóm: quỹ = tổng ứng − tổng chi mục (MVP).
@immutable
class LeaderDashboardModel {
  const LeaderDashboardModel({
    required this.balanceVnd,
    required this.totalThuVnd,
    required this.totalChiVnd,
    required this.memberCount,
    required this.collectUnpaid,
    required this.collectPending,
    required this.collectDone,
    required this.reimburseRows,
  });

  final int balanceVnd;
  final int totalThuVnd;
  final int totalChiVnd;
  final int memberCount;
  final List<CollectRowUi> collectUnpaid;
  final List<CollectRowUi> collectPending;
  final List<CollectRowUi> collectDone;
  final List<ReimburseRowUi> reimburseRows;
}

@immutable
class GroupDetailSnapshot {
  const GroupDetailSnapshot({
    required this.groupTitle,
    required this.memberCount,
    required this.totalTripSpendVnd,
    required this.viewerNetVnd,
    required this.viewerOweVnd,
    required this.viewerLendVnd,
    required this.oweExpenseCount,
    required this.lendExpenseCount,
  });

  final String groupTitle;
  final int memberCount;
  final int totalTripSpendVnd;
  final int viewerNetVnd;
  final int viewerOweVnd;
  final int viewerLendVnd;
  final int oweExpenseCount;
  final int lendExpenseCount;
}

@immutable
class GroupDetailLoaded {
  const GroupDetailLoaded({
    required this.title,
    required this.snapshot,
    required this.expenses,
    required this.viewerMemberId,
  });

  final String title;
  final GroupDetailSnapshot snapshot;
  final List<ExpenseListRowUi> expenses;
  final String viewerMemberId;
}

@immutable
class ExpenseListRowUi {
  const ExpenseListRowUi({
    required this.expenseId,
    required this.title,
    required this.subtitle,
    required this.amountLabel,
    required this.statusText,
    required this.statusColorArgb,
    required this.isViewerPayer,
  });

  final String expenseId;
  final String title;
  final String subtitle;
  final String amountLabel;
  final String statusText;
  final int statusColorArgb;
  final bool isViewerPayer;
}

@immutable
class ExpensePayerRowVm {
  const ExpensePayerRowVm({
    required this.memberId,
    required this.displayName,
    required this.amountVnd,
  });

  final String memberId;
  final String displayName;
  final int amountVnd;
}

/// Net theo **một** mục chi: share − advance (đồng). Dương = phải trả thêm trong mục này; âm = đã trả hơn phần.
@immutable
class ExpenseMemberNetRowVm {
  const ExpenseMemberNetRowVm({
    required this.memberId,
    required this.displayName,
    required this.netVnd,
  });

  final String memberId;
  final String displayName;
  final int netVnd;
}

@immutable
class ExpenseDetailVm {
  const ExpenseDetailVm({
    required this.expenseId,
    required this.groupId,
    required this.title,
    required this.categoryLabel,
    required this.amountTotalVnd,
    required this.splitSummaryLine,
    required this.splitMode,
    required this.acceptedCount,
    required this.payers,
    required this.memberNets,
    required this.createdAtMs,
    required this.note,
    required this.viewerMemberId,
  });

  final String expenseId;
  final String groupId;
  final String title;
  final String categoryLabel;
  final int amountTotalVnd;
  final String splitSummaryLine;
  final String splitMode;
  final int acceptedCount;
  final List<ExpensePayerRowVm> payers;
  final List<ExpenseMemberNetRowVm> memberNets;
  final int createdAtMs;
  final String? note;
  final String viewerMemberId;
}

enum GroupListTagKind { collect, settled, balanced }

@immutable
class GroupListRowVm {
  const GroupListRowVm({
    required this.groupId,
    required this.title,
    required this.subtitle,
    required this.tagKind,
    required this.amountLine,
    required this.pillText,
    required this.pillBgArgb,
    required this.pillTextArgb,
    required this.amountArgb,
    required this.avatarCircles,
    required this.badgePlus,
    required this.updatedAtMs,
  });

  final String groupId;
  final String title;
  final String subtitle;
  final GroupListTagKind tagKind;
  final String amountLine;
  final String pillText;
  final int pillBgArgb;
  final int pillTextArgb;
  final int amountArgb;
  final int avatarCircles;
  final int badgePlus;
  final int updatedAtMs;
}
