import 'package:chia_tien/data/formatting.dart';
import 'package:chia_tien/data/models/ledger_models.dart';
import 'package:chia_tien/domain/repositories/ledger_repository.dart';
import 'package:chia_tien/domain/repositories/share_view_repository.dart';
import 'package:chia_tien/presentation/widgets/view_readonly_banner.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'add_expense_screen.dart';
import 'expense_detail_screen.dart';
import 'group_members_screen.dart';
import 'share_session_screen.dart';
import 'leader_summary_screen.dart';
import 'leave_group_screen.dart';
import 'reimbursement_screen.dart';

/// Màn chi tiết nhóm — dữ liệu Hive (chủ) hoặc snapshot read-only (thành viên).
class GroupDetailScreen extends StatelessWidget {
  const GroupDetailScreen({
    super.key,
    required this.groupId,
    this.snapshotId,
    this.readOnly = false,
  });

  final String groupId;
  final String? snapshotId;
  final bool readOnly;

  bool get _viewMode => readOnly || snapshotId != null;

  static const double _phoneWidth = 390;

  static const List<Color> _expIconBg = [
    Color(0xFFFEF3C7),
    Color(0xFFE2DFFF),
    Color(0xFF6BFF8F),
    Color(0xFFF3F4F6),
  ];

  static const List<IconData> _expIcons = [
    Icons.restaurant_outlined,
    Icons.train_outlined,
    Icons.bed_outlined,
    Icons.shopping_bag_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final ledger = context.read<LedgerRepository>();
    final shareView = context.read<ShareViewRepository>();
    final sid = snapshotId;
    return FutureBuilder<GroupDetailLoaded>(
      future: sid != null
          ? shareView.loadGroupDetail(sid)
          : ledger.loadGroupDetail(groupId),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: Color(0xFFF8F9FA),
            body: SafeArea(
              child: Center(
                child: CircularProgressIndicator(color: Color(0xFF3525CD)),
              ),
            ),
          );
        }
        if (snap.hasError || !snap.hasData) {
          return Scaffold(
            backgroundColor: const Color(0xFFF8F9FA),
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Color(0xFF191C1D)),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              title: const Text('Lỗi'),
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  snap.error?.toString() ?? 'Không tải được nhóm.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        final data = snap.data!;
        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          floatingActionButton:
              _viewMode ? null : _FabAdd(groupId: groupId),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          body: SafeArea(
            child: Center(
              child: SizedBox(
                width: _phoneWidth,
                child: Column(
                  children: [
                    _DetailAppBar(
                      title: data.title,
                      groupId: groupId,
                      readOnly: _viewMode,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(24, 16, 24, _viewMode ? 24 : 100),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (sid != null)
                              FutureBuilder(
                                future: shareView.getSession(sid),
                                builder: (context, sessSnap) {
                                  final session = sessSnap.data;
                                  if (session == null) return const SizedBox.shrink();
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: ViewReadonlyBanner(session: session),
                                  );
                                },
                              ),
                            _TotalTripCard(
                              totalLabel: 'TỔNG CHI TIÊU CHUYẾN ĐI',
                              totalAmount: formatVndShort(data.snapshot.totalTripSpendVnd),
                              memberCountText:
                                  'Chia sẻ giữa ${data.snapshot.memberCount} thành viên',
                              onLeaderTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => LeaderSummaryScreen(
                                      groupId: groupId,
                                      snapshotId: sid,
                                      readOnly: _viewMode,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            _YourShareCard(
                              snapshot: data.snapshot,
                              groupId: groupId,
                              snapshotId: sid,
                              readOnly: _viewMode,
                            ),
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'Lịch sử chi tiêu',
                                  style: TextStyle(
                                    color: Color(0xFF191C1D),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    height: 1.5,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.filter_list,
                                      size: 18,
                                      color: Color(0xFF3525CD),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Hạng mục',
                                      style: TextStyle(
                                        color: Color(0xFF3525CD),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        height: 1.43,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            if (data.expenses.isEmpty)
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text(
                                  _viewMode
                                      ? 'Chưa có mục chi trong bản xem này.'
                                      : 'Chưa có mục chi nào. Nhấn + để thêm.',
                                  style: TextStyle(
                                    color: Color(0xFF464555),
                                    fontSize: 14,
                                  ),
                                ),
                              )
                            else
                              for (var i = 0; i < data.expenses.length; i++) ...[
                                if (i > 0) const SizedBox(height: 16),
                                _ExpenseTile(
                                  iconBg: _expIconBg[i % _expIconBg.length],
                                  icon: _expIcons[i % _expIcons.length],
                                  title: data.expenses[i].title,
                                  subtitle: data.expenses[i].subtitle,
                                  amount: data.expenses[i].amountLabel,
                                  statusText: data.expenses[i].statusText,
                                  statusColor: Color(data.expenses[i].statusColorArgb),
                                  leadingBadge: data.expenses[i].isViewerPayer
                                      ? _MeBadge()
                                      : null,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => ExpenseDetailScreen(
                                          groupId: groupId,
                                          expenseId: data.expenses[i].expenseId,
                                          snapshotId: sid,
                                          readOnly: _viewMode,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                          ],
                        ),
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
  }
}

class _DetailAppBar extends StatelessWidget {
  const _DetailAppBar({
    required this.title,
    required this.groupId,
    this.readOnly = false,
  });

  final String title;
  final String groupId;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, color: Color(0xFF191C1D)),
          ),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF191C1D),
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.4,
                letterSpacing: -0.5,
              ),
            ),
          ),
          if (!readOnly) ...[
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ShareSessionScreen(
                      groupId: groupId,
                      groupTitle: title,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.qr_code_2, color: Color(0xFF3525CD)),
              tooltip: 'Chia sẻ xem',
            ),
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => GroupMembersScreen(groupId: groupId),
                  ),
                );
              },
              icon: const Icon(Icons.group_outlined, color: Color(0xFF3525CD)),
            ),
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => LeaveGroupScreen(groupId: groupId),
                  ),
                );
              },
              icon: const Icon(Icons.settings_outlined, color: Color(0xFF191C1D)),
            ),
          ],
        ],
      ),
    );
  }
}

class _TotalTripCard extends StatelessWidget {
  const _TotalTripCard({
    required this.totalLabel,
    required this.totalAmount,
    required this.memberCountText,
    required this.onLeaderTap,
  });

  final String totalLabel;
  final String totalAmount;
  final String memberCountText;
  final VoidCallback onLeaderTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: ShapeDecoration(
        gradient: const LinearGradient(
          begin: Alignment(0.21, -0.21),
          end: Alignment(0.79, 1.21),
          colors: [Color(0xFF3525CD), Color(0xFF4F46E5)],
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Opacity(
                      opacity: 0.8,
                      child: Text(
                        totalLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          height: 1.5,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      totalAmount,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 44,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        letterSpacing: -2.2,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onLeaderTap,
                icon: Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Colors.white.withValues(alpha: 0.9),
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const _OverlapAvatarRow(circles: 3, badgeText: '+2'),
              const SizedBox(width: 16),
              Expanded(
                child: Opacity(
                  opacity: 0.9,
                  child: Text(
                    memberCountText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.43,
                    ),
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

class _OverlapAvatarRow extends StatelessWidget {
  const _OverlapAvatarRow({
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
    const double overlapOffset = 22;
    final double width = size + (total - 1) * overlapOffset;

    Widget circle(Color bg, Widget child) {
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
              child: circle(const Color(0xFFEBEBEB), const SizedBox.shrink()),
            ),
          if (badgeText != null)
            Positioned(
              left: circles * overlapOffset,
              top: 0,
              child: circle(
                const Color(0xFFE1E3E4),
                Text(
                  badgeText!,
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

class _YourShareCard extends StatelessWidget {
  const _YourShareCard({
    required this.snapshot,
    required this.groupId,
    this.snapshotId,
    this.readOnly = false,
  });

  final GroupDetailSnapshot snapshot;
  final String groupId;
  final String? snapshotId;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final owe = snapshot.viewerOweVnd;
    final lend = snapshot.viewerLendVnd;
    final oweFrac = owe > 0 ? 1.0 : 0.0;
    final lendFrac = lend > 0 ? 0.85 : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'PHẦN CỦA BẠN',
                style: TextStyle(
                  color: Color(0xFF464555),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                  letterSpacing: 1,
                ),
              ),
              if (!readOnly)
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0x336BFF8F),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ReimbursementScreen(groupId: groupId),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.table_chart_outlined,
                      size: 16,
                      color: Color(0xFF006E2F),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            formatVndShort(owe),
            style: const TextStyle(
              color: Color(0xFF191C1D),
              fontSize: 24,
              fontWeight: FontWeight.w700,
              height: 1.33,
            ),
          ),
          const SizedBox(height: 12),
          _ThinBar(
            fillColor: const Color(0xFFBA1A1A),
            fillFraction: oweFrac,
          ),
          const SizedBox(height: 8),
          Text(
            owe > 0
                ? 'Bạn đang nợ tổng cộng ${formatVndShort(owe)} từ ${snapshot.oweExpenseCount} khoản chi (theo net mục).'
                : 'Bạn không nợ thêm trên các mục đang tính.',
            style: const TextStyle(
              color: Color(0xFF464555),
              fontSize: 11,
              fontWeight: FontWeight.w400,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            formatVndShort(lend),
            style: const TextStyle(
              color: Color(0xFF191C1D),
              fontSize: 24,
              fontWeight: FontWeight.w700,
              height: 1.33,
            ),
          ),
          const SizedBox(height: 12),
          _ThinBar(
            fillColor: const Color(0xFF006E2F),
            fillFraction: lendFrac,
          ),
          const SizedBox(height: 8),
          Text(
            lend > 0
                ? 'Bạn đang ứng / cho mượn tổng ${formatVndShort(lend)} trên ${snapshot.lendExpenseCount} mục.'
                : 'Không có khoản ứng đang hiển thị trên mục.',
            style: const TextStyle(
              color: Color(0xFF464555),
              fontSize: 11,
              fontWeight: FontWeight.w400,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThinBar extends StatelessWidget {
  const _ThinBar({
    required this.fillColor,
    required this.fillFraction,
  });

  final Color fillColor;
  final double fillFraction;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(9999),
      child: SizedBox(
        height: 6,
        width: double.infinity,
        child: Stack(
          children: [
            Container(color: const Color(0xFFE1E3E4)),
            FractionallySizedBox(
              widthFactor: fillFraction.clamp(0.0, 1.0),
              alignment: Alignment.centerLeft,
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: fillColor,
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MeBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF3525CD),
        borderRadius: BorderRadius.circular(9999),
      ),
      child: const Text(
        'TÔI',
        style: TextStyle(
          color: Colors.white,
          fontSize: 8,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({
    required this.iconBg,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.statusText,
    required this.statusColor,
    this.leadingBadge,
    this.onTap,
  });

  final Color iconBg;
  final IconData icon;
  final String title;
  final String subtitle;
  final String amount;
  final String statusText;
  final Color statusColor;
  final Widget? leadingBadge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: ShapeDecoration(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 22, color: const Color(0xFF464555)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFF191C1D),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (leadingBadge != null) ...[
                          leadingBadge!,
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Text(
                            subtitle,
                            style: const TextStyle(
                              color: Color(0xFF464555),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              height: 1.33,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    amount,
                    style: const TextStyle(
                      color: Color(0xFF191C1D),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    statusText,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FabAdd extends StatelessWidget {
  const _FabAdd({required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          final saved = await Navigator.of(context).push<bool>(
            MaterialPageRoute<bool>(
              builder: (_) => AddExpenseScreen(groupId: groupId),
            ),
          );
          if (saved == true && context.mounted) {
            await Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => GroupDetailScreen(groupId: groupId),
              ),
            );
          }
        },
        child: Ink(
          width: 64,
          height: 64,
          decoration: ShapeDecoration(
            gradient: const LinearGradient(
              begin: Alignment(0, 0),
              end: Alignment(1, 1),
              colors: [Color(0xFF3525CD), Color(0xFF4F46E5)],
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x664D44E3),
                blurRadius: 32,
                offset: Offset(0, 12),
                spreadRadius: -8,
              ),
            ],
          ),
          child: const Icon(Icons.add, color: Colors.white, size: 30),
        ),
      ),
    );
  }
}
