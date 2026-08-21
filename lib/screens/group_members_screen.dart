import 'package:chia_tien/domain/entities/friend_entity.dart';
import 'package:chia_tien/domain/entities/group_entity.dart';
import 'package:chia_tien/domain/repositories/friend_repository.dart';
import 'package:chia_tien/domain/repositories/group_repository.dart';
import 'package:chia_tien/domain/repositories/ledger_repository.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'add_friend_screen.dart';

/// Danh sách thành viên nhóm + lời mời chờ — dữ liệu Hive, có tìm kiếm.
class GroupMembersScreen extends StatefulWidget {
  const GroupMembersScreen({super.key, required this.groupId});

  final String groupId;

  static const double phoneWidth = 390;
  static const Color _bg = Color(0xFFF8F9FA);
  static const Color _purple = Color(0xFF3525CD);
  static const Color _indigo = Color(0xFF4F46E5);
  static const Color _muted = Color(0xFF777587);
  static const Color _subtle = Color(0xFF464555);
  static const Color _searchBg = Color(0xFFE1E3E4);
  static const Color _hint = Color(0xFF6B7280);

  @override
  State<GroupMembersScreen> createState() => _GroupMembersScreenState();
}

class _GroupMembersScreenState extends State<GroupMembersScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String? _viewerMemberId;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadViewer());
  }

  Future<void> _loadViewer() async {
    if (!mounted) return;
    final v = await context
        .read<LedgerRepository>()
        .resolveViewerMemberId(widget.groupId);
    if (mounted) setState(() => _viewerMemberId = v);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String get _q => _searchCtrl.text.trim().toLowerCase();

  bool _nameMatch(String name) =>
      _q.isEmpty || name.toLowerCase().contains(_q);

  List<GroupMemberEntity> _sortBucket(List<GroupMemberEntity> list) {
    final out = [...list];
    int cmp(GroupMemberEntity a, GroupMemberEntity b) {
      if (a.role == 'owner' && b.role != 'owner') return -1;
      if (b.role == 'owner' && a.role != 'owner') return 1;
      return a.displayName
          .toLowerCase()
          .compareTo(b.displayName.toLowerCase());
    }
    out.sort(cmp);
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final groups = context.read<GroupRepository>();
    final memberRepo = context.read<GroupMemberRepository>();

    return FutureBuilder<GroupEntity?>(
      future: groups.getGroupById(widget.groupId),
      builder: (context, gSnap) {
        if (gSnap.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: GroupMembersScreen._bg,
            body: SafeArea(
              child: Center(
                child: CircularProgressIndicator(color: GroupMembersScreen._purple),
              ),
            ),
          );
        }
        if (gSnap.hasError || gSnap.data == null) {
          return Scaffold(
            backgroundColor: GroupMembersScreen._bg,
            appBar: AppBar(
              backgroundColor: GroupMembersScreen._bg,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: GroupMembersScreen._purple),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              title: const Text('Lỗi'),
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  gSnap.error?.toString() ?? 'Không tìm thấy nhóm.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        final group = gSnap.data!;

        return StreamBuilder<List<GroupMemberEntity>>(
          stream: memberRepo.watchMembersForGroup(widget.groupId),
          builder: (context, mSnap) {
            return StreamBuilder<List<GroupInviteEntity>>(
              stream: memberRepo.watchInvitesForGroup(widget.groupId),
              builder: (context, iSnap) {
                final members = mSnap.data ?? [];
                final invites = iSnap.data ?? [];
                final active =
                    members.where((m) => m.leftAt == null).toList();
                final left =
                    members.where((m) => m.leftAt != null).toList();
                final activeSorted = _sortBucket(active);
                final leftSorted = _sortBucket(left);
                final activeFiltered = activeSorted
                    .where((m) => _nameMatch(m.displayName))
                    .toList();
                final leftFiltered = leftSorted
                    .where((m) => _nameMatch(m.displayName))
                    .toList();
                final pendingInvites = invites
                    .where((i) => i.status.toLowerCase() == 'pending')
                    .toList();

                return Scaffold(
                  backgroundColor: GroupMembersScreen._bg,
                  body: SafeArea(
                    child: Center(
                      child: SizedBox(
                        width: GroupMembersScreen.phoneWidth,
                        child: Column(
                          children: [
                            _appBar(context, groupTitle: group.title),
                            Expanded(
                              child: ListView(
                                padding:
                                    const EdgeInsets.fromLTRB(24, 8, 24, 24),
                                children: [
                                  _searchField(),
                                  const SizedBox(height: 8),
                                  Text(
                                    group.title,
                                    style: const TextStyle(
                                      color: GroupMembersScreen._subtle,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 12),
                                  _summaryCard(
                                    activeCount: active.length,
                                    leftCount: left.length,
                                  ),
                                  const SizedBox(height: 20),
                                  if (activeFiltered.isNotEmpty) ...[
                                    _sectionLabel('ĐANG THAM GIA'),
                                    const SizedBox(height: 10),
                                    for (final m in activeFiltered) ...[
                                      _MemberTile(
                                        member: m,
                                        isViewer: m.id == _viewerMemberId,
                                        leftAtMs: null,
                                        onOpenDetail: () => _openMemberSheet(
                                          context,
                                          m,
                                          leftAtMs: null,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                    ],
                                  ],
                                  if (leftFiltered.isNotEmpty) ...[
                                    _sectionLabel('ĐÃ RỜI NHÓM'),
                                    const SizedBox(height: 10),
                                    for (final m in leftFiltered) ...[
                                      _MemberTile(
                                        member: m,
                                        isViewer: m.id == _viewerMemberId,
                                        leftAtMs: m.leftAt,
                                        onOpenDetail: () => _openMemberSheet(
                                          context,
                                          m,
                                          leftAtMs: m.leftAt,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                    ],
                                  ],
                                  if (pendingInvites.isNotEmpty) ...[
                                    _sectionLabel('LỜI MỜI CHỜ'),
                                    const SizedBox(height: 10),
                                    FutureBuilder<Map<String, String>>(
                                      key: ValueKey(
                                        pendingInvites
                                            .map((e) => e.id)
                                            .join(','),
                                      ),
                                      future: _friendNamesForInvites(
                                        memberRepo,
                                        pendingInvites,
                                      ),
                                      builder: (context, fnSnap) {
                                        final names = fnSnap.data ?? {};
                                        return Column(
                                          children: [
                                            for (final inv in pendingInvites)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: 12,
                                                ),
                                                child: _PendingInviteTile(
                                                  inviteeName: names[inv
                                                          .inviteeFriendId] ??
                                                      'Đang tải…',
                                                  onCancel: () =>
                                                      _declineInvite(
                                                    context,
                                                    inv,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        );
                                      },
                                    ),
                                  ],
                                  if (activeFiltered.isEmpty &&
                                      leftFiltered.isEmpty &&
                                      members.isNotEmpty &&
                                      _q.isNotEmpty)
                                    const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 24),
                                      child: Text(
                                        'Không có thành viên khớp tìm kiếm.',
                                        style: TextStyle(
                                          color: GroupMembersScreen._muted,
                                          fontSize: 14,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  if (members.isEmpty)
                                    const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 24),
                                      child: Text(
                                        'Nhóm chưa có thành viên.',
                                        style: TextStyle(
                                          color: GroupMembersScreen._muted,
                                          fontSize: 14,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _appBar(BuildContext context, {required String groupTitle}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, color: GroupMembersScreen._purple),
          ),
          Expanded(
            child: Column(
              children: [
                const Text(
                  'Thành viên',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: GroupMembersScreen._purple,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    height: 1.56,
                    letterSpacing: -0.45,
                  ),
                ),
                Text(
                  groupTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: GroupMembersScreen._muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _showAddMemberOptions(context),
            tooltip: 'Thêm thành viên',
            icon: const Icon(
              Icons.person_add_alt_1_outlined,
              color: GroupMembersScreen._purple,
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchField() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: GroupMembersScreen._searchBg,
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.centerLeft,
      child: TextField(
        controller: _searchCtrl,
        style: const TextStyle(
          color: Color(0xFF191C1D),
          fontSize: 16,
          fontWeight: FontWeight.w400,
        ),
        decoration: const InputDecoration(
          hintText: 'Tìm kiếm thành viên...',
          hintStyle: TextStyle(
            color: GroupMembersScreen._hint,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          prefixIcon: Icon(Icons.search, size: 22, color: GroupMembersScreen._hint),
          prefixIconConstraints: BoxConstraints(minWidth: 40, minHeight: 40),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(
          color: GroupMembersScreen._muted,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _summaryCard({required int activeCount, required int leftCount}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment(0.41, -0.41),
          end: Alignment(0.59, 1.41),
          colors: [GroupMembersScreen._purple, GroupMembersScreen._indigo],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1E4D44E3),
            blurRadius: 32,
            offset: Offset(0, 12),
            spreadRadius: -8,
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -24,
            top: -32,
            child: Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Opacity(
                opacity: 0.8,
                child: Text(
                  'ĐANG HOẠT ĐỘNG',
                  style: TextStyle(
                    color: const Color(0xFFDAD7FF),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    activeCount.toString().padLeft(2, '0'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      height: 1.11,
                      letterSpacing: -0.9,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 6),
                    child: Text(
                      'thành viên',
                      style: TextStyle(
                        color: Color(0xFFDAD7FF),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
              if (leftCount > 0) ...[
                const SizedBox(height: 12),
                Text(
                  '$leftCount người đã rời nhóm (vẫn lưu trong lịch sử)',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _showAddMemberOptions(BuildContext context) {
    const textColor = Color(0xFF191C1D);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Thêm thành viên',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ListTile(
                  leading:
                      const Icon(Icons.people_outline, color: GroupMembersScreen._indigo),
                  title: const Text(
                    'Chọn từ danh bạ',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(
                    'Bạn đã lưu trong tab Bạn bè',
                    style: TextStyle(
                      color: GroupMembersScreen._muted,
                      fontSize: 13,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _showPickFriendsSheet(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.edit_outlined, color: GroupMembersScreen._indigo),
                  title: const Text(
                    'Thêm vào danh bạ (thủ công)',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(
                    'Nhập tên, SĐT hoặc email — sau đó thêm vào nhóm từ danh bạ',
                    style: TextStyle(
                      color: GroupMembersScreen._muted,
                      fontSize: 13,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const AddFriendScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPickFriendsSheet(BuildContext context) {
    final parentContext = context;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetCtx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.4,
          maxChildSize: 0.92,
          builder: (_, scrollController) {
            return _PickFriendsForGroupPanel(
              parentContext: parentContext,
              sheetContext: sheetCtx,
              scrollController: scrollController,
              groupId: widget.groupId,
              tryAddFriend: _addFriendAsGroupMember,
            );
          },
        );
      },
    );
  }

  Future<bool> _addFriendAsGroupMember(
    BuildContext messengerContext,
    FriendEntity friend,
  ) async {
    final repo = messengerContext.read<GroupMemberRepository>();
    final name = friend.displayName.trim().isEmpty ? 'Bạn bè' : friend.displayName.trim();
    try {
      await repo.addMemberFromFriend(
        groupId: widget.groupId,
        friendId: friend.id,
        displayName: name,
      );
      if (messengerContext.mounted) {
        ScaffoldMessenger.of(messengerContext).showSnackBar(
          SnackBar(content: Text('Đã thêm $name vào nhóm.')),
        );
      }
      return true;
    } catch (e) {
      if (messengerContext.mounted) {
        ScaffoldMessenger.of(messengerContext).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
      return false;
    }
  }

  void _openMemberSheet(
    BuildContext context,
    GroupMemberEntity m, {
    required int? leftAtMs,
  }) {
    final joined = _formatDate(m.joinedAt);
    final left = leftAtMs != null ? _formatDate(leftAtMs) : null;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: GroupMembersScreen._bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              m.displayName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF191C1D),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              m.role == 'owner' ? 'Trưởng nhóm' : 'Thành viên',
              style: const TextStyle(
                color: GroupMembersScreen._muted,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            _sheetRow('Tham gia', joined),
            if (left != null) _sheetRow('Rời nhóm', left),
            if (m.friendId != null)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                  'Liên kết danh bạ: có',
                  style: TextStyle(
                    color: GroupMembersScreen._subtle,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _sheetRow(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              k,
              style: const TextStyle(
                color: GroupMembersScreen._muted,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              v,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(0xFF191C1D),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _declineInvite(BuildContext context, GroupInviteEntity inv) async {
    final repo = context.read<GroupMemberRepository>();
    final now = DateTime.now().millisecondsSinceEpoch;
    try {
      await repo.declineGroupInvite(inv.id, now);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã huỷ lời mời.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    }
  }
}

String _formatDate(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return '${d.day}/${d.month}/${d.year}';
}

Future<Map<String, String>> _friendNamesForInvites(
  GroupMemberRepository repo,
  List<GroupInviteEntity> pending,
) async {
  final ids = pending.map((e) => e.inviteeFriendId).toSet();
  return repo.friendNamesForInviteeIds(ids);
}

String _initialsFromName(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.length >= 2 &&
      parts[0].isNotEmpty &&
      parts[1].isNotEmpty) {
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
  if (parts.isNotEmpty && parts[0].isNotEmpty) {
    return parts[0].length >= 2
        ? parts[0].substring(0, 2).toUpperCase()
        : parts[0][0].toUpperCase();
  }
  return '?';
}

class _PickFriendsForGroupPanel extends StatefulWidget {
  const _PickFriendsForGroupPanel({
    required this.parentContext,
    required this.sheetContext,
    required this.scrollController,
    required this.groupId,
    required this.tryAddFriend,
  });

  final BuildContext parentContext;
  final BuildContext sheetContext;
  final ScrollController scrollController;
  final String groupId;
  final Future<bool> Function(BuildContext, FriendEntity) tryAddFriend;

  @override
  State<_PickFriendsForGroupPanel> createState() =>
      _PickFriendsForGroupPanelState();
}

class _PickFriendsForGroupPanelState extends State<_PickFriendsForGroupPanel> {
  final TextEditingController _q = TextEditingController();
  String? _busyFriendId;

  @override
  void initState() {
    super.initState();
    _q.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  String get _needle => _q.text.trim().toLowerCase();

  bool _nameOk(String name) =>
      _needle.isEmpty || name.toLowerCase().contains(_needle);

  @override
  Widget build(BuildContext context) {
    final memberRepo = context.read<GroupMemberRepository>();
    final friendRepo = context.read<FriendRepository>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Chọn từ danh bạ',
            style: TextStyle(
              color: Color(0xFF191C1D),
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _q,
            style: const TextStyle(
              color: Color(0xFF191C1D),
              fontSize: 16,
            ),
            decoration: InputDecoration(
              hintText: 'Tìm theo tên…',
              hintStyle: TextStyle(
                color: GroupMembersScreen._hint,
                fontSize: 16,
              ),
              filled: true,
              fillColor: GroupMembersScreen._searchBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              prefixIcon: Icon(Icons.search, color: GroupMembersScreen._hint),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: StreamBuilder<List<GroupMemberEntity>>(
            stream: memberRepo.watchMembersForGroup(widget.groupId),
            builder: (context, mSnap) {
              return StreamBuilder<List<GroupInviteEntity>>(
                stream: memberRepo.watchInvitesForGroup(widget.groupId),
                builder: (context, iSnap) {
                  return StreamBuilder<List<FriendEntity>>(
                    stream: friendRepo.watchAll(),
                    builder: (context, fSnap) {
                      final activeFriendIds = (mSnap.data ?? [])
                          .where((m) =>
                              m.leftAt == null &&
                              m.friendId != null &&
                              m.friendId!.isNotEmpty)
                          .map((m) => m.friendId!)
                          .toSet();
                      final pendingFriendIds = (iSnap.data ?? [])
                          .where((inv) =>
                              inv.status.toLowerCase() == 'pending')
                          .map((inv) => inv.inviteeFriendId)
                          .toSet();
                      final blocked = {...activeFriendIds, ...pendingFriendIds};
                      var list = (fSnap.data ?? [])
                          .where((f) => !blocked.contains(f.id))
                          .where((f) => _nameOk(f.displayName))
                          .toList();
                      list.sort((a, b) => a.displayName
                          .toLowerCase()
                          .compareTo(b.displayName.toLowerCase()));

                      if (list.isEmpty) {
                        return ListView(
                          controller: widget.scrollController,
                          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                          children: [
                            Text(
                              (fSnap.data ?? []).isEmpty
                                  ? 'Danh bạ trống. Dùng "Thêm vào danh bạ (thủ công)" hoặc tab Bạn bè trước.'
                                  : 'Không còn bạn nào khả dụng (đã trong nhóm, đang chờ mời, hoặc không khớp tìm kiếm).',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: GroupMembersScreen._muted,
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                          ],
                        );
                      }

                      return ListView.separated(
                        controller: widget.scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final f = list[index];
                          final busy = _busyFriendId == f.id;
                          return Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: busy
                                  ? null
                                  : () async {
                                      setState(() => _busyFriendId = f.id);
                                      final ok = await widget.tryAddFriend(
                                        widget.parentContext,
                                        f,
                                      );
                                      if (mounted) {
                                        setState(() => _busyFriendId = null);
                                        if (ok) {
                                          Navigator.of(widget.sheetContext)
                                              .maybePop();
                                        }
                                      }
                                    },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: const Color(0xFFE2DFFF),
                                      foregroundColor:
                                          GroupMembersScreen._purple,
                                      child: busy
                                          ? const SizedBox(
                                              width: 22,
                                              height: 22,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: GroupMembersScreen._purple,
                                              ),
                                            )
                                          : Text(
                                              _initialsFromName(f.displayName),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 14,
                                              ),
                                            ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Text(
                                        f.displayName.trim().isEmpty
                                            ? 'Bạn bè'
                                            : f.displayName.trim(),
                                        style: const TextStyle(
                                          color: Color(0xFF191C1D),
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.add_circle_outline,
                                      color: GroupMembersScreen._purple
                                          .withValues(alpha: busy ? 0.35 : 1),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({
    required this.member,
    required this.isViewer,
    required this.leftAtMs,
    required this.onOpenDetail,
  });

  final GroupMemberEntity member;
  final bool isViewer;
  final int? leftAtMs;
  final VoidCallback onOpenDetail;

  static const Color _green = Color(0xFF007432);

  @override
  Widget build(BuildContext context) {
    final isOwner = member.role == 'owner';
    final left = leftAtMs != null;
    final subtitle = left
        ? 'Đã rời · ${_formatDate(leftAtMs!)}'
        : (isViewer ? 'Bạn · tham gia ${_formatDate(member.joinedAt)}' : 'Tham gia ${_formatDate(member.joinedAt)}');

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onOpenDetail,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _AvatarWithBadge(
                showLeaderBadge: isOwner,
                initials: _initialsFromName(member.displayName),
                dimmed: left,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            member.displayName,
                            style: TextStyle(
                              color: left
                                  ? GroupMembersScreen._muted
                                  : const Color(0xFF191C1D),
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              height: 1.5,
                              decoration: left
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                        if (isViewer) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE2DFFF),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'BẠN',
                              style: TextStyle(
                                color: GroupMembersScreen._purple,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isOwner
                                ? const Color(0x336BFF8F)
                                : const Color(0xFFE1E3E4),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            isOwner ? 'TRƯỞNG NHÓM' : 'THÀNH VIÊN',
                            style: TextStyle(
                              color:
                                  isOwner ? _green : GroupMembersScreen._subtle,
                              fontSize: 10,
                              fontWeight:
                                  isOwner ? FontWeight.w700 : FontWeight.w500,
                              height: 1.5,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: GroupMembersScreen._muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        height: 1.33,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onOpenDetail,
                icon: const Icon(Icons.more_vert, color: GroupMembersScreen._muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarWithBadge extends StatelessWidget {
  const _AvatarWithBadge({
    required this.showLeaderBadge,
    required this.initials,
    this.dimmed = false,
  });

  final bool showLeaderBadge;
  final String initials;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: dimmed
                    ? const Color(0xFFF3F4F5)
                    : const Color(0xFFE2E3E4),
                shape: BoxShape.circle,
                border: Border.all(
                  color: showLeaderBadge
                      ? const Color(0xFFE2DFFF)
                      : Colors.transparent,
                  width: 2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0C000000),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                initials,
                style: TextStyle(
                  color: dimmed
                      ? GroupMembersScreen._muted
                      : const Color(0xFF464555),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (showLeaderBadge)
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: const Color(0xFF6BFF8F),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(Icons.star, size: 10, color: Color(0xFF007432)),
              ),
            ),
        ],
      ),
    );
  }
}

class _PendingInviteTile extends StatelessWidget {
  const _PendingInviteTile({
    required this.inviteeName,
    required this.onCancel,
  });

  final String inviteeName;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFFE1E3E4),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mail_outline,
                color: GroupMembersScreen._muted,
                size: 22,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Chờ phản hồi',
                    style: TextStyle(
                      color: Color(0xFF191C1D),
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Mời $inviteeName vào nhóm',
                    style: const TextStyle(
                      color: GroupMembersScreen._muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      height: 1.33,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onCancel,
              icon: const Icon(Icons.close, color: GroupMembersScreen._muted),
              tooltip: 'Huỷ lời mời',
            ),
          ],
        ),
      ),
    );
  }
}
