import 'package:chia_tien/theme/clay_tokens.dart';
import 'package:chia_tien/widgets/clay/clay_background.dart';
import 'package:chia_tien/widgets/clay/clay_header.dart';
import 'package:chia_tien/widgets/clay/clay_section_header.dart';
import 'package:chia_tien/widgets/clay/clay_surface.dart';
import 'package:chia_tien/widgets/clay/clay_tab_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../domain/entities/view_session.dart';
import '../domain/repositories/ledger_repository.dart';
import '../domain/repositories/share_view_repository.dart';
import '../widgets/app_bottom_nav.dart';
import 'activity_screen.dart';
import 'friends_screen.dart';
import 'settings_screen.dart';
import 'friend_qr_scan_screen.dart';
import 'group_detail_screen.dart';
import 'group_new_screen.dart';

String _tagLabel(GroupListTagKind k) {
  switch (k) {
    case GroupListTagKind.collect:
      return 'KHOẢN THU';
    case GroupListTagKind.settled:
      return 'TẤT TOÁN';
    case GroupListTagKind.balanced:
      return 'CÂN BẰNG';
  }
}

Color _tagColor(GroupListTagKind k) {
  switch (k) {
    case GroupListTagKind.collect:
      return const Color(0xFF006E2F);
    case GroupListTagKind.settled:
      return const Color(0xFFBA1A1A);
    case GroupListTagKind.balanced:
      return const Color(0xFF464555);
  }
}

class GroupListScreen extends StatefulWidget {
  const GroupListScreen({super.key});

  static const double phoneWidth = 390;
  static const double headerHeight = 68;

  @override
  State<GroupListScreen> createState() => _GroupListScreenState();
}

class _GroupListScreenState extends State<GroupListScreen> {
  Future<List<ViewSession>>? _viewSessionsFuture;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reloadViewSessions());
  }

  void _reloadViewSessions() {
    setState(() {
      _viewSessionsFuture =
          context.read<ShareViewRepository>().listSessions();
    });
  }

  Future<void> _openCreateGroup() async {
    final gid = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const GroupNewScreen()),
    );
    if (gid != null && mounted) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => GroupDetailScreen(groupId: gid),
        ),
      );
    }
  }

  Future<void> _openScanViewGroup() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const FriendQrScanScreen(
          purpose: QrScanPurpose.viewGroup,
        ),
      ),
    );
    if (mounted) _reloadViewSessions();
  }

  Future<void> _openAllActiveGroups() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const ActiveGroupsListScreen()),
    );
  }

  Future<void> _openAllViewedGroups() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const ViewedGroupsListScreen()),
    );
    if (mounted) _reloadViewSessions();
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTokens.of(context);
    return ClayTabScaffold(
      phoneWidth: GroupListScreen.phoneWidth,
      activeIndex: 0,
      onNavTap: (i) {
        if (i == 1) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const FriendsScreen(),
            ),
          );
        } else if (i == 2) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const ActivityScreen(),
            ),
          );
        } else if (i == 3) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const SettingsScreen(),
            ),
          );
        }
      },
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ClayHeader(title: 'Chia tiền'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(
                top: 8,
                left: 24,
                right: 24,
                bottom: AppBottomNav.navHeight + 22,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SummaryCard(),
                  const SizedBox(height: 24),
                  ClaySectionHeader(
                    title: 'Nhóm đang hoạt động',
                    onAdd: _openCreateGroup,
                    onSeeAll: _openAllActiveGroups,
                  ),
                              const SizedBox(height: 16),
                              StreamBuilder<List<GroupListRowVm>>(
                                stream: context
                                    .read<LedgerRepository>()
                                    .watchGroupListRows(),
                                builder: (context, snap) {
                                  if (snap.connectionState ==
                                      ConnectionState.waiting) {
                                    return Padding(
                                      padding: const EdgeInsets.all(32),
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          color: clay.primary,
                                        ),
                                      ),
                                    );
                                  }
                                  final rows = snap.data ?? [];
                                  if (rows.isEmpty) {
                                    return Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Text(
                                        'Chưa có nhóm. Dùng nút + để tạo nhóm mới.',
                                        style: TextStyle(
                                          color: clay.textSecondary,
                                          fontSize: 14,
                                        ),
                                      ),
                                    );
                                  }
                                  final latest = rows.first;
                                  return _GroupCard(
                                    title: latest.title,
                                    subtitle: latest.subtitle,
                                    tagText: _tagLabel(latest.tagKind),
                                    tagColor: _tagColor(latest.tagKind),
                                    amountText: latest.amountLine,
                                    amountColor: Color(latest.amountArgb),
                                    pillBg: Color(latest.pillBgArgb),
                                    pillText: latest.pillText,
                                    pillTextColor: Color(latest.pillTextArgb),
                                    avatarRow: _MiniAvatarRow(
                                      circles: latest.avatarCircles,
                                      badgeText: latest.badgePlus > 0
                                          ? '+${latest.badgePlus}'
                                          : null,
                                    ),
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => GroupDetailScreen(
                                            groupId: latest.groupId,
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                              const SizedBox(height: 32),
                              ClaySectionHeader(
                                title: 'Nhóm đang xem',
                                onAdd: _openScanViewGroup,
                                onSeeAll: _openAllViewedGroups,
                              ),
                              const SizedBox(height: 16),
                              FutureBuilder<List<ViewSession>>(
                                future: _viewSessionsFuture,
                                builder: (context, viewSnap) {
                                  if (viewSnap.connectionState ==
                                      ConnectionState.waiting) {
                                    return const SizedBox.shrink();
                                  }
                                  final sessions = viewSnap.data ?? [];
                                  if (sessions.isEmpty) {
                                    return Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Text(
                                        'Chưa có bản xem. Nhấn + để quét QR chia://view.',
                                        style: TextStyle(
                                          color: clay.textSecondary,
                                          fontSize: 14,
                                        ),
                                      ),
                                    );
                                  }
                                  return _ViewSessionCard(session: sessions.first);
                                },
                              ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard();

  @override
  Widget build(BuildContext context) {
    final clay = ClayTokens.of(context);
    return ClaySurface(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      borderRadius: BorderRadius.circular(28),
      gradient: clay.primaryGradient,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            width: 278,
            child: Text(
              'TỔNG QUAN SỐ DƯ',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w500,
                height: 1.5,
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _AmountBlock(label: 'Bạn được trả', value: '300k', alignRight: false),
              _AmountBlock(label: 'Bạn nợ', value: '120k', alignRight: true),
            ],
          ),
          const SizedBox(height: 20),
          const _ProgressBlock(
            progressLabel: 'DÒNG THẶNG DƯ',
            progressText: '70% THANH KHOẢN',
            progress: 0.7,
          ),
        ],
      ),
    );
  }
}

class _AmountBlock extends StatelessWidget {
  const _AmountBlock({
    required this.label,
    required this.value,
    required this.alignRight,
  });

  final String label;
  final String value;
  final bool alignRight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 130,
      child: Column(
        crossAxisAlignment:
            alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.33,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: alignRight ? 20 : 30,
              fontWeight: FontWeight.w700,
              height: alignRight ? 1.4 : 1.2,
              letterSpacing: alignRight ? -0.5 : -0.75,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBlock extends StatelessWidget {
  const _ProgressBlock({
    required this.progressLabel,
    required this.progressText,
    required this.progress,
  });

  final String progressLabel;
  final String progressText;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 8,
          width: double.infinity,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9999),
            child: Stack(
              children: [
                Container(
                  color: Colors.white.withOpacity(0.2),
                ),
                FractionallySizedBox(
                  widthFactor: progress.clamp(0, 1),
                  alignment: Alignment.centerLeft,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color(0xFF6BFF8F),
                      borderRadius: BorderRadius.all(Radius.circular(9999)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              progressLabel,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 10,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
            Text(
              progressText,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 10,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.title,
    required this.subtitle,
    required this.tagText,
    required this.tagColor,
    required this.amountText,
    required this.amountColor,
    required this.pillBg,
    required this.pillText,
    required this.pillTextColor,
    required this.avatarRow,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final String tagText;
  final Color tagColor;
  final String amountText;
  final Color amountColor;
  final Color pillBg;
  final String pillText;
  final Color pillTextColor;
  final Widget avatarRow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final clay = ClayTokens.of(context);
    return ClaySurface(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7E8E9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 160,
                        child: Text(
                          title,
                          style: TextStyle(
                            color: clay.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: clay.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          height: 1.33,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    tagText,
                    style: TextStyle(
                      color: tagColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    amountText,
                    style: TextStyle(
                      color: amountColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      height: 1.56,
                    ),
                  ),
                ],
              ),
            ],
          ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  avatarRow,
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: ShapeDecoration(
                      color: pillBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      pillText,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: pillTextColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        height: 1.33,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
    );
  }
}

class _MiniAvatarRow extends StatelessWidget {
  const _MiniAvatarRow({
    required this.circles,
    this.badgeText,
  });

  final int circles;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    final total = circles + (badgeText != null ? 1 : 0);
    if (total <= 0) return const SizedBox.shrink();

    const double size = 32;
    const double overlapOffset = 22; // < size => overlap like the design
    final double width = size + (total - 1) * overlapOffset;

    Widget avatarCircle({required Color bg, required Widget child}) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(width: 2, color: Colors.white),
          color: bg,
        ),
        child: Center(child: child),
      );
    }

    return SizedBox(
      width: width,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (int i = 0; i < circles; i++)
            Positioned(
              left: i * overlapOffset,
              top: 0,
              child: avatarCircle(
                bg: const Color(0xFFE7E8E9),
                child: const SizedBox.shrink(),
              ),
            ),
          if (badgeText != null)
            Positioned(
              left: circles * overlapOffset,
              top: 0,
              child: avatarCircle(
                bg: const Color(0xFFE1E3E4),
                child: Text(
                  badgeText!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF464555),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    height: 1.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Danh sách đầy đủ nhóm bạn tạo (chủ).
class ActiveGroupsListScreen extends StatelessWidget {
  const ActiveGroupsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final clay = ClayTokens.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ClayBackground(
        child: SafeArea(
          child: Center(
            child: SizedBox(
              width: GroupListScreen.phoneWidth,
              child: Column(
                children: [
                  ClayHeader(
                    title: 'Nhóm đang hoạt động',
                    leading: ClayHeader.backButton(context),
                    centerTitle: false,
                  ),
                  Expanded(
                    child: StreamBuilder<List<GroupListRowVm>>(
              stream: context.read<LedgerRepository>().watchGroupListRows(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(color: clay.primary),
                  );
                }
                final rows = snap.data ?? [];
                if (rows.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Chưa có nhóm. Tạo nhóm mới từ tab Nhóm.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: clay.textSecondary),
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  itemCount: rows.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, i) {
                    final row = rows[i];
                    return _GroupCard(
                      title: row.title,
                      subtitle: row.subtitle,
                      tagText: _tagLabel(row.tagKind),
                      tagColor: _tagColor(row.tagKind),
                      amountText: row.amountLine,
                      amountColor: Color(row.amountArgb),
                      pillBg: Color(row.pillBgArgb),
                      pillText: row.pillText,
                      pillTextColor: Color(row.pillTextArgb),
                      avatarRow: _MiniAvatarRow(
                        circles: row.avatarCircles,
                        badgeText:
                            row.badgePlus > 0 ? '+${row.badgePlus}' : null,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                GroupDetailScreen(groupId: row.groupId),
                          ),
                        );
                      },
                    );
                  },
                );
              },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Danh sách đầy đủ nhóm snapshot read-only.
class ViewedGroupsListScreen extends StatelessWidget {
  const ViewedGroupsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final clay = ClayTokens.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ClayBackground(
        child: SafeArea(
          child: Center(
            child: SizedBox(
              width: GroupListScreen.phoneWidth,
              child: Column(
                children: [
                  ClayHeader(
                    title: 'Nhóm đang xem',
                    leading: ClayHeader.backButton(context),
                    centerTitle: false,
                  ),
                  Expanded(
                    child: FutureBuilder<List<ViewSession>>(
              future: context.read<ShareViewRepository>().listSessions(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(color: clay.primary),
                  );
                }
                final sessions = snap.data ?? [];
                if (sessions.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Chưa có bản xem. Quét QR chia://view từ chủ nhóm.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: clay.textSecondary),
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  itemCount: sessions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) =>
                      _ViewSessionCard(session: sessions[i]),
                );
              },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ViewSessionCard extends StatelessWidget {
  const _ViewSessionCard({required this.session});

  final ViewSession session;

  String _exportedLabel() {
    final d = session.exportedAt.toLocal();
    return '${d.day}/${d.month}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTokens.of(context);
    final host = session.hostDisplayName.isNotEmpty
        ? session.hostDisplayName
        : 'Chủ nhóm';
    return ClaySurface(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => GroupDetailScreen(
              groupId: session.groupId,
              snapshotId: session.snapshotId,
              readOnly: true,
            ),
          ),
        );
      },
      child: Row(
        children: [
          ClaySurface(
            width: 44,
            height: 44,
            borderRadius: BorderRadius.circular(14),
            color: clay.activeTabBg,
            variant: ClayVariant.flat,
            child: Icon(
              Icons.visibility_outlined,
              color: clay.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.groupTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: clay.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Từ $host · ${_exportedLabel()}',
                  style: TextStyle(
                    color: clay.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: clay.textMuted),
        ],
      ),
    );
  }
}

