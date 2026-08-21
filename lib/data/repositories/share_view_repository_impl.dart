import 'package:chia_tien/data/datasources/local/share_view_store.dart';
import 'package:chia_tien/data/datasources/remote/share_remote_client.dart';
import 'package:chia_tien/data/share/bundle_ledger_reader.dart';
import 'package:chia_tien/data/share/share_bundle.dart';
import 'package:chia_tien/data/share/share_uri.dart';
import 'package:chia_tien/domain/entities/view_session.dart';
import 'package:chia_tien/domain/repositories/ledger_repository.dart';
import 'package:chia_tien/domain/repositories/share_view_repository.dart';

class ShareViewRepositoryImpl implements ShareViewRepository {
  ShareViewRepositoryImpl({ShareRemoteClient? client})
      : _client = client ?? ShareRemoteClient();

  final ShareRemoteClient _client;

  @override
  Future<List<ViewSession>> listSessions() => ShareViewStore.listSessions();

  @override
  Future<ViewSession?> getSession(String snapshotId) =>
      ShareViewStore.getSession(snapshotId);

  @override
  Future<ShareBundle?> loadBundle(String snapshotId) async {
    final session = await ShareViewStore.getSession(snapshotId);
    if (session == null) return null;
    return ShareViewStore.loadBundle(session);
  }

  @override
  Future<ViewSession> receiveFromHost(ShareViewUri uri) async {
    if (uri.groupId.isEmpty) {
      throw ShareRemoteException('Mã QR thiếu mã nhóm.');
    }
    final ok = await _client.checkHealth(uri);
    if (!ok) {
      throw ShareRemoteException(
        'Không kết nối được máy chủ. Kiểm tra cùng Wi-Fi và phiên Share còn bật.',
      );
    }
    final manifest = await _client.fetchManifest(uri);
    if (manifest.groupId != uri.groupId) {
      throw ShareRemoteException('Mã nhóm không khớp manifest.');
    }
    final bundle = await _client.fetchBundle(uri);
    return ShareViewStore.saveBundle(bundle);
  }

  @override
  Future<void> setViewerMember(String snapshotId, String memberId) async {
    final session = await ShareViewStore.getSession(snapshotId);
    if (session == null) throw StateError('Không tìm thấy bản xem.');
    await ShareViewStore.updateSession(session.copyWith(viewerMemberId: memberId));
  }

  Future<BundleLedgerReader> _reader(String snapshotId) async {
    final session = await ShareViewStore.getSession(snapshotId);
    if (session == null) throw StateError('Không tìm thấy bản xem.');
    final bundle = await ShareViewStore.loadBundle(session);
    if (bundle == null) throw StateError('File snapshot đã mất.');
    return BundleLedgerReader(bundle);
  }

  @override
  Future<GroupDetailLoaded> loadGroupDetail(String snapshotId) async {
    final session = await ShareViewStore.getSession(snapshotId);
    if (session == null) throw StateError('Không tìm thấy bản xem.');
    final reader = await _reader(snapshotId);
    return reader.loadGroupDetail(session.viewerMemberId ?? '');
  }

  @override
  Future<ExpenseDetailVm> loadExpenseDetail({
    required String snapshotId,
    required String expenseId,
  }) async {
    final session = await ShareViewStore.getSession(snapshotId);
    if (session == null) throw StateError('Không tìm thấy bản xem.');
    final reader = await _reader(snapshotId);
    return reader.loadExpenseDetail(expenseId, session.viewerMemberId ?? '');
  }

  @override
  Future<LeaderDashboardModel> getLeaderDashboard(String snapshotId) async {
    final reader = await _reader(snapshotId);
    return reader.getLeaderDashboard();
  }

  @override
  Future<void> removeSession(String snapshotId) =>
      ShareViewStore.removeSession(snapshotId);
}
