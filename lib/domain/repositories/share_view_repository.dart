import 'package:chia_tien/data/share/share_bundle.dart';
import 'package:chia_tien/data/share/share_uri.dart';
import 'package:chia_tien/domain/entities/view_session.dart';
import 'package:chia_tien/domain/repositories/ledger_repository.dart';

abstract class ShareViewRepository {
  Future<List<ViewSession>> listSessions();

  Future<ViewSession?> getSession(String snapshotId);

  Future<ShareBundle?> loadBundle(String snapshotId);

  Future<ViewSession> receiveFromHost(ShareViewUri uri);

  Future<void> setViewerMember(String snapshotId, String memberId);

  Future<GroupDetailLoaded> loadGroupDetail(String snapshotId);

  Future<ExpenseDetailVm> loadExpenseDetail({
    required String snapshotId,
    required String expenseId,
  });

  Future<LeaderDashboardModel> getLeaderDashboard(String snapshotId);

  Future<void> removeSession(String snapshotId);
}
