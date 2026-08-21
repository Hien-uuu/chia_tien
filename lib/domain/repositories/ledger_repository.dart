import 'package:chia_tien/data/models/ledger_models.dart';

export 'package:chia_tien/data/models/ledger_models.dart';

class ReimbursementListItemVm {
  const ReimbursementListItemVm({
    required this.name,
    required this.amountVnd,
    required this.amountLabel,
    required this.statusLabel,
    required this.statusBadge,
    required this.status,
  });

  final String name;
  final int amountVnd;
  final String amountLabel;
  final String statusLabel;
  final String statusBadge;
  final ReimbursementUiStatus status;
}

enum ReimbursementUiStatus { done, pending, unpaid }

abstract class LedgerRepository {
  Future<String?> getGroupTitle(String groupId);
  Future<String?> getLocalFriendId();
  Future<String?> resolveViewerMemberId(String groupId);
  Future<GroupDetailLoaded> loadGroupDetail(String groupId);
  Future<List<MemberNetEntry>> computeMemberNets(String groupId);
  Future<bool> memberMayRequestLeaveOrdinary({
    required String groupId,
    required String memberId,
  });
  Future<LeaderDashboardModel> getLeaderDashboard(String groupId);
  Future<GroupDetailSnapshot> getGroupDetailSnapshot({
    required String groupId,
    required String viewerMemberId,
  });
  Future<List<ExpenseListRowUi>> getExpenseRows({
    required String groupId,
    required String viewerMemberId,
  });
  Future<ExpenseDetailVm> loadExpenseDetail({
    required String groupId,
    required String expenseId,
  });
  Stream<List<GroupListRowVm>> watchGroupListRows();
  Future<List<ReimbursementListItemVm>> getTreasurerReimbursementsVm(String groupId);
}
