import 'package:chia_tien/data/formatting.dart';
import 'package:chia_tien/domain/repositories/ledger_repository.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ReimbursementScreen extends StatelessWidget {
  const ReimbursementScreen({super.key, required this.groupId});

  final String groupId;

  static const Color _bg = Color(0xFFF8F9FA);
  static const Color _purple = Color(0xFF3525CD);
  static const Color _indigo = Color(0xFF4F46E5);
  static const Color _text = Color(0xFF191C1D);
  static const Color _muted = Color(0xFF777587);
  static const Color _green = Color(0xFF006E2F);
  static const Color _red = Color(0xFFBA1A1A);

  @override
  Widget build(BuildContext context) {
    final ledger = context.read<LedgerRepository>();
    return FutureBuilder(
      future: ledger.getTreasurerReimbursementsVm(groupId),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: _bg,
            body: SafeArea(
              child: Center(
                child: CircularProgressIndicator(color: _purple),
              ),
            ),
          );
        }
        final vms = snap.data ?? [];
        final members = vms
            .map(
              (v) => _ReimbursementItem(
                name: v.name,
                amount: v.amountLabel,
                statusLabel: v.statusLabel,
                statusBadge: v.statusBadge,
                status: switch (v.status) {
                  ReimbursementUiStatus.done => _ReimbursementStatus.done,
                  ReimbursementUiStatus.pending => _ReimbursementStatus.pending,
                  ReimbursementUiStatus.unpaid => _ReimbursementStatus.unpaid,
                },
              ),
            )
            .toList();
        final totalOpen = vms
            .where(
              (v) =>
                  v.status == ReimbursementUiStatus.pending ||
                  v.status == ReimbursementUiStatus.unpaid,
            )
            .fold<int>(0, (a, b) => a + b.amountVnd);

        return Scaffold(
          backgroundColor: _bg,
          body: SafeArea(
            child: Center(
              child: SizedBox(
                width: 390,
                child: Column(
                  children: [
                    _HeaderBar(onBack: () => Navigator.of(context).maybePop()),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _OverviewCard(
                              totalLine: formatVnd(totalOpen),
                            ),
                            const SizedBox(height: 28),
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Danh sách phải hoàn',
                                    style: TextStyle(
                                      color: _text,
                                      fontSize: 32 / 1.6,
                                      fontWeight: FontWeight.w700,
                                      height: 1.4,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0x4C6BFF8F),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '${members.length} Người',
                                    style: const TextStyle(
                                      color: _green,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      height: 1.43,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            if (members.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(16),
                                child: Text(
                                  'Chưa có lệnh hoàn trả từ treasurer_reimbursements.',
                                  style: TextStyle(color: _muted, fontSize: 14),
                                ),
                              )
                            else
                              for (final item in members) ...[
                                _MemberTile(item: item),
                                const SizedBox(height: 12),
                              ],
                            const SizedBox(height: 20),
                            const _ProgressCard(),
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

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8F9FA),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, color: ReimbursementScreen._purple),
          ),
          const Expanded(
            child: Text(
              'Hoàn trả người đã ứng',
              style: TextStyle(
                color: ReimbursementScreen._purple,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.4,
                letterSpacing: -0.5,
              ),
            ),
          ),
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: ReimbursementScreen._purple,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.account_balance_outlined,
              size: 18,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.totalLine});

  final String totalLine;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'TỔNG QUAN QUYẾT TOÁN',
          style: TextStyle(
            color: ReimbursementScreen._muted,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            height: 1.5,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment(0.33, -0.33),
              end: Alignment(0.67, 1.33),
              colors: [ReimbursementScreen._purple, ReimbursementScreen._indigo],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x19000000),
                blurRadius: 6,
                offset: Offset(0, 4),
                spreadRadius: -4,
              ),
              BoxShadow(
                color: Color(0x19000000),
                blurRadius: 15,
                offset: Offset(0, 10),
                spreadRadius: -3,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Cần hoàn tất tổng cộng (chưa xong)',
                style: TextStyle(
                  color: Color(0xCCFFFFFF),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 1.43,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                totalLine,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 44,
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                  letterSpacing: -2.2,
                ),
              ),
              const SizedBox(height: 12),
              const _DoneChip(),
            ],
          ),
        ),
      ],
    );
  }
}

class _DoneChip extends StatelessWidget {
  const _DoneChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0x1AFFFFFF),
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_outline, size: 14, color: Colors.white),
          SizedBox(width: 8),
          Text(
            'Đã thu đủ từ các thành viên',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w400,
              height: 1.33,
            ),
          ),
        ],
      ),
    );
  }
}

enum _ReimbursementStatus { done, pending, unpaid }

class _ReimbursementItem {
  const _ReimbursementItem({
    required this.name,
    required this.amount,
    required this.statusLabel,
    required this.statusBadge,
    required this.status,
  });

  final String name;
  final String amount;
  final String statusLabel;
  final String statusBadge;
  final _ReimbursementStatus status;
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.item});

  final _ReimbursementItem item;

  @override
  Widget build(BuildContext context) {
    final bool done = item.status == _ReimbursementStatus.done;
    final bool pending = item.status == _ReimbursementStatus.pending;
    final Color labelColor = done
        ? ReimbursementScreen._muted
        : pending
            ? ReimbursementScreen._purple
            : ReimbursementScreen._red;
    final Color amountColor = done ? ReimbursementScreen._green : ReimbursementScreen._text;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          _AvatarWithBadge(status: item.status, name: item.name),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.statusLabel,
                  style: TextStyle(
                    color: labelColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.name,
                  style: const TextStyle(
                    color: ReimbursementScreen._text,
                    fontSize: 30 / 1.6,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                item.amount,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: amountColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  height: 1.56,
                  letterSpacing: -0.45,
                ),
              ),
              const SizedBox(height: 4),
              _StatusBadge(
                text: item.statusBadge,
                status: item.status,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AvatarWithBadge extends StatelessWidget {
  const _AvatarWithBadge({required this.status, required this.name});

  final _ReimbursementStatus status;
  final String name;

  @override
  Widget build(BuildContext context) {
    final Color badgeColor = switch (status) {
      _ReimbursementStatus.done => ReimbursementScreen._green,
      _ReimbursementStatus.pending => ReimbursementScreen._purple,
      _ReimbursementStatus.unpaid => const Color(0xFFFFDAD6),
    };
    final IconData icon = switch (status) {
      _ReimbursementStatus.done => Icons.check,
      _ReimbursementStatus.pending => Icons.arrow_forward,
      _ReimbursementStatus.unpaid => Icons.close,
    };
    final Color iconColor = status == _ReimbursementStatus.unpaid
        ? ReimbursementScreen._red
        : Colors.white;

    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: const Color(0xFFE1E3E4),
            child: Text(
              name.substring(0, 1).toUpperCase(),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: ReimbursementScreen._text,
              ),
            ),
          ),
          Positioned(
            right: -2,
            bottom: -1,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: badgeColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Icon(icon, size: 12, color: iconColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.text, required this.status});

  final String text;
  final _ReimbursementStatus status;

  @override
  Widget build(BuildContext context) {
    final Color bg = switch (status) {
      _ReimbursementStatus.done => const Color(0x196BFF8F),
      _ReimbursementStatus.pending => Colors.transparent,
      _ReimbursementStatus.unpaid => const Color(0x4CE2DFFF),
    };
    final Color fg = switch (status) {
      _ReimbursementStatus.done => const Color(0x99006E2F),
      _ReimbursementStatus.pending => ReimbursementScreen._muted,
      _ReimbursementStatus.unpaid => ReimbursementScreen._purple,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: fg,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          height: 1.5,
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F5),
        borderRadius: BorderRadius.circular(24),
        border: const Border(
          left: BorderSide(width: 4, color: ReimbursementScreen._green),
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TIẾN ĐỘ HOÀN TRẢ',
            style: TextStyle(
              color: Color(0xFF464555),
              fontSize: 14,
              fontWeight: FontWeight.w700,
              height: 1.43,
              letterSpacing: 0.7,
            ),
          ),
          SizedBox(height: 12),
          _SegmentedProgress(),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _LegendDot(color: ReimbursementScreen._green, text: '68% Xong'),
              _LegendDot(color: ReimbursementScreen._purple, text: '18% Chờ'),
              _LegendDot(color: Color(0xFFE1E3E4), text: '14% Treo'),
            ],
          ),
        ],
      ),
    );
  }
}

class _SegmentedProgress extends StatelessWidget {
  const _SegmentedProgress();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 12,
      child: Row(
        children: [
          Expanded(
            flex: 68,
            child: Container(
              decoration: BoxDecoration(
                color: ReimbursementScreen._green,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            flex: 18,
            child: Container(
              decoration: BoxDecoration(
                color: ReimbursementScreen._purple,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            flex: 14,
            child: Container(
              decoration: BoxDecoration(
                color: Color(0xFFE1E3E4),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            color: ReimbursementScreen._muted,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
