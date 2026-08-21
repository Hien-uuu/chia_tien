import 'package:chia_tien/core/constants/app_constants.dart';
import 'package:chia_tien/core/device/device_identity.dart';
import 'package:chia_tien/data/datasources/local/hive_local_storage.dart';
import 'package:chia_tien/data/repositories/hive_expense_repository.dart';
import 'package:chia_tien/data/repositories/hive_friend_invite_repository.dart';
import 'package:chia_tien/data/repositories/hive_friend_repository.dart';
import 'package:chia_tien/data/repositories/hive_group_repository.dart';
import 'package:chia_tien/data/repositories/hive_ledger_repository.dart';
import 'package:chia_tien/data/repositories/hive_profile_repository.dart';
import 'package:chia_tien/data/repositories/share_view_repository_impl.dart';
import 'package:chia_tien/data/share/share_bundle.dart';
import 'package:chia_tien/data/share/share_uri.dart';
import 'package:chia_tien/domain/entities/friend_entity.dart';
import 'package:chia_tien/domain/entities/group_entity.dart';
import 'package:chia_tien/domain/entities/view_session.dart';
import 'package:chia_tien/domain/repositories/expense_repository.dart';
import 'package:chia_tien/domain/repositories/friend_invite_repository.dart';
import 'package:chia_tien/domain/repositories/friend_repository.dart';
import 'package:chia_tien/domain/repositories/group_repository.dart';
import 'package:chia_tien/domain/repositories/ledger_repository.dart';
import 'package:chia_tien/domain/repositories/profile_repository.dart';
import 'package:chia_tien/domain/repositories/share_view_repository.dart';
import 'package:chia_tien/presentation/providers/share_session_provider.dart';

/// Composition root — Factory + Singleton (Hive storage).
class AppDependencies {
  AppDependencies._({
    required this.storage,
    required this.profileRepository,
    required this.groupRepository,
    required this.groupMemberRepository,
    required this.ledgerRepository,
    required this.expenseRepository,
    required this.friendRepository,
    required this.friendInviteRepository,
    required this.shareSessionProvider,
    required this.shareViewRepository,
  });

  final HiveLocalStorage storage;
  final ProfileRepository profileRepository;
  final GroupRepository groupRepository;
  final GroupMemberRepository groupMemberRepository;
  final LedgerRepository ledgerRepository;
  final ExpenseRepository expenseRepository;
  final FriendRepository friendRepository;
  final FriendInviteRepository friendInviteRepository;
  final ShareSessionProvider shareSessionProvider;
  final ShareViewRepository shareViewRepository;

  static AppDependencies? _instance;

  static AppDependencies get instance {
    final i = _instance;
    if (i == null) {
      throw StateError('Gọi AppDependencies.init() trước runApp.');
    }
    return i;
  }

  static Future<AppDependencies> init() async {
    if (_instance != null) return _instance!;

    final storage = HiveLocalStorage.instance;
    await storage.init();
    await storage.setMetadata(AppConstants.metadataSchemaVersion, '2');

    final profile = HiveProfileRepository(storage);
    await profile.ensureLocalProfile();

    final groups = HiveGroupRepository(storage, profile);
    final members = HiveGroupMemberRepository(storage, groups);
    final ledger = HiveLedgerRepository(storage);
    final expense = HiveExpenseRepository(storage, ledger, groups);
    final friends = HiveFriendRepository(storage);
    final friendInvites = HiveFriendInviteRepository(storage, friends, profile);
    final share = ShareSessionProvider(
      storage: storage,
      ledger: ledger,
      profile: profile,
    );
    final shareView = ShareViewRepositoryImpl();

    _instance = AppDependencies._(
      storage: storage,
      profileRepository: profile,
      groupRepository: groups,
      groupMemberRepository: members,
      ledgerRepository: ledger,
      expenseRepository: expense,
      friendRepository: friends,
      friendInviteRepository: friendInvites,
      shareSessionProvider: share,
      shareViewRepository: shareView,
    );
    return _instance!;
  }

  static Never _web() => throw UnsupportedError('Không hỗ trợ trên web.');

  static AppDependencies stub() {
    return AppDependencies._(
      storage: HiveLocalStorage.instance,
      profileRepository: _WebProfile(),
      groupRepository: _WebGroup(),
      groupMemberRepository: _WebGroupMember(),
      ledgerRepository: _WebLedger(),
      expenseRepository: _WebExpense(),
      friendRepository: _WebFriend(),
      friendInviteRepository: _WebFriendInvite(),
      shareSessionProvider: ShareSessionProvider.stub(),
      shareViewRepository: _WebShareView(),
    );
  }
}

class _WebShareView implements ShareViewRepository {
  Future<T> _webF<T>() async => AppDependencies._web();
  Stream<T> _webStream<T>() => AppDependencies._web();

  @override
  Future<List<ViewSession>> listSessions() => _webF();
  @override
  Future<ViewSession?> getSession(String snapshotId) => _webF();
  @override
  Future<ShareBundle?> loadBundle(String snapshotId) => _webF();
  @override
  Future<ViewSession> receiveFromHost(ShareViewUri uri) => _webF();
  @override
  Future<void> setViewerMember(String snapshotId, String memberId) => _webF();
  @override
  Future<GroupDetailLoaded> loadGroupDetail(String snapshotId) => _webF();
  @override
  Future<ExpenseDetailVm> loadExpenseDetail({
    required String snapshotId,
    required String expenseId,
  }) =>
      _webF();
  @override
  Future<LeaderDashboardModel> getLeaderDashboard(String snapshotId) => _webF();
  @override
  Future<void> removeSession(String snapshotId) => _webF();
}

class _WebProfile implements ProfileRepository {
  @override
  Future<void> ensureLocalProfile() async => AppDependencies._web();
  @override
  Future<LocalProfileEntity?> getLocalProfile() async => AppDependencies._web();
  @override
  Future<bool> isProfileComplete() async => AppDependencies._web();
  @override
  Future<void> saveLocalProfile({
    required String displayName,
    String? phone,
    String? email,
    String? qrNoteUri,
  }) async =>
      AppDependencies._web();
}

class _WebGroup implements GroupRepository {
  @override
  Future<String> createGroup({required String title, String? categoryLabel}) =>
      _webF();
  @override
  Future<GroupEntity?> getGroupById(String id) => _webF();
  @override
  Stream<List<GroupEntity>> watchAllGroups() => _webStream();
  @override
  Future<void> touchGroupUpdatedAt(String groupId, int updatedAt) => _webF();
  Future<T> _webF<T>() async => AppDependencies._web();
  Stream<T> _webStream<T>() => AppDependencies._web();
}

class _WebGroupMember implements GroupMemberRepository {
  @override
  Future<List<GroupMemberEntity>> getMembersForGroup(String groupId) => _webF();
  @override
  Stream<List<GroupMemberEntity>> watchMembersForGroup(String groupId) =>
      _webStream();
  @override
  Future<void> addMemberFromFriend({
    required String groupId,
    required String friendId,
    required String displayName,
  }) =>
      _webF();
  @override
  Stream<List<GroupInviteEntity>> watchInvitesForGroup(String groupId) =>
      _webStream();
  @override
  Future<void> declineGroupInvite(String inviteId, int respondedAt) => _webF();
  @override
  Future<Map<String, String>> friendNamesForInviteeIds(Set<String> friendIds) =>
      _webF();
  Future<T> _webF<T>() async => AppDependencies._web();
  Stream<T> _webStream<T>() => AppDependencies._web();
}

class _WebLedger implements LedgerRepository {
  Future<T> _webF<T>() async => AppDependencies._web();
  Stream<T> _webStream<T>() => AppDependencies._web();

  @override
  Future<String?> getGroupTitle(String groupId) => _webF();
  @override
  Future<String?> getLocalFriendId() => _webF();
  @override
  Future<String?> resolveViewerMemberId(String groupId) => _webF();
  @override
  Future<GroupDetailLoaded> loadGroupDetail(String groupId) => _webF();
  @override
  Future<List<MemberNetEntry>> computeMemberNets(String groupId) => _webF();
  @override
  Future<bool> memberMayRequestLeaveOrdinary({
    required String groupId,
    required String memberId,
  }) =>
      _webF();
  @override
  Future<LeaderDashboardModel> getLeaderDashboard(String groupId) => _webF();
  @override
  Future<GroupDetailSnapshot> getGroupDetailSnapshot({
    required String groupId,
    required String viewerMemberId,
  }) =>
      _webF();
  @override
  Future<List<ExpenseListRowUi>> getExpenseRows({
    required String groupId,
    required String viewerMemberId,
  }) =>
      _webF();
  @override
  Future<ExpenseDetailVm> loadExpenseDetail({
    required String groupId,
    required String expenseId,
  }) =>
      _webF();
  @override
  Stream<List<GroupListRowVm>> watchGroupListRows() => _webStream();
  @override
  Future<List<ReimbursementListItemVm>> getTreasurerReimbursementsVm(
    String groupId,
  ) =>
      _webF();
}

class _WebExpense implements ExpenseRepository {
  @override
  Future<void> createEqualSplitExpense({
    required String groupId,
    required String title,
    required int amountTotal,
    required List<ExpensePayerLineInput> payers,
    required List<String> participantMemberIds,
    String? category,
    String? note,
  }) =>
      AppDependencies._web();
}

class _WebFriend implements FriendRepository {
  Future<T> _webF<T>() async => AppDependencies._web();
  Stream<T> _webStream<T>() => AppDependencies._web();

  @override
  Future<List<FriendEntity>> getAll() => _webF();
  @override
  Stream<List<FriendEntity>> watchAll() => _webStream();
  @override
  Future<FriendEntity?> getById(String id) => _webF();
  @override
  Future<String> create({
    required String displayName,
    String? phone,
    String? email,
    String? peerPublicId,
    String? qrNoteUri,
  }) =>
      _webF();
  @override
  Future<FriendEntity?> findByPeerPublicId(String peerPublicId) => _webF();
  @override
  Future<void> update(String id, {String? displayName, String? phone, String? email}) =>
      _webF();
  @override
  Future<void> delete(String id) => _webF();
}

class _WebFriendInvite implements FriendInviteRepository {
  Future<T> _webF<T>() async => AppDependencies._web();
  Stream<T> _webStream<T>() => AppDependencies._web();

  @override
  Future<String> createOutgoingInvite({
    required String toPeerPublicId,
    required String fromDisplayName,
  }) =>
      _webF();
  @override
  Future<void> ensureIncomingFromScan(InviteQrParts parts) => _webF();
  @override
  Future<String> acceptInvite(String inviteId) => _webF();
  @override
  Future<void> declineInvite(String inviteId) => _webF();
  @override
  Future<void> applyInviteAck(InviteAckQrParts parts) => _webF();
  @override
  Stream<List<FriendInviteEntity>> watchIncomingOpen() => _webStream();
  @override
  Stream<int> watchIncomingOpenCount() => _webStream();
}
