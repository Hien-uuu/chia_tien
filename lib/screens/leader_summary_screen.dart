import 'package:chia_tien/data/formatting.dart';
import 'package:chia_tien/data/models/ledger_models.dart';
import 'package:chia_tien/domain/repositories/ledger_repository.dart';
import 'package:chia_tien/domain/repositories/share_view_repository.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Tổng hợp trưởng nhóm: số dư, cần thu, cần hoàn (net + thanh toán, spec 7.4).
class LeaderSummaryScreen extends StatelessWidget {
  const LeaderSummaryScreen({
    super.key,
    required this.groupId,
    this.snapshotId,
    this.readOnly = false,
  });

  final String groupId;
  final String? snapshotId;
  final bool readOnly;

  static const double _phoneWidth = 390;
  static const Color _bg = Color(0xFFF8F9FA);
  static const Color _purple = Color(0xFF3525CD);
  static const Color _indigo = Color(0xFF4F46E5);
  static const Color _text = Color(0xFF191C1D);
  static const Color _muted = Color(0xFF777587);
  static const Color _red = Color(0xFFBA1A1A);
  static const Color _green = Color(0xFF006E2F);
  static const Color _border = Color(0xFFEDEEEF);

  @override
  Widget build(BuildContext context) {
    final ledger = context.read<LedgerRepository>();
    final shareView = context.read<ShareViewRepository>();
    final sid = snapshotId;
    return FutureBuilder<LeaderDashboardModel>(
      future: sid != null
          ? shareView.getLeaderDashboard(sid)
          : ledger.getLeaderDashboard(groupId),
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
        if (snap.hasError || !snap.hasData) {
          return Scaffold(
            backgroundColor: _bg,
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: _purple),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              title: const Text('Lỗi'),
            ),
            body: Center(
              child: Text(snap.error?.toString() ?? 'Không tải được dữ liệu.'),
            ),
          );
        }
        final m = snap.data!;
        return Scaffold(
          backgroundColor: _bg,
          body: SafeArea(
            child: Center(
              child: SizedBox(
                width: _phoneWidth,
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(child: _appBar(context)),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          _balanceCard(m),
                          const SizedBox(height: 32),
                          _collectHeader(
                            countLabel: '${m.memberCount} thành viên',
                          ),
                          const SizedBox(height: 16),
                          if (m.collectUnpaid.isEmpty &&
                              m.collectPending.isEmpty &&
                              m.collectDone.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                'Không có khoản cần thu (net dương) đang hiển thị.',
                                style: TextStyle(color: _muted, fontSize: 14),
                              ),
                            )
                          else ...[
                            for (final r in m.collectUnpaid) ...[
                              _collectRowUi(r),
                              const SizedBox(height: 16),
                            ],
                            for (final r in m.collectPending) ...[
                              _collectRowUi(r, isPendingStyle: true),
                              const SizedBox(height: 16),
                            ],
                            for (final r in m.collectDone) ...[
                              _collectDoneRowUi(r),
                              const SizedBox(height: 16),
                            ],
                          ],
                          const SizedBox(height: 16),
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Cần hoàn',
                              style: TextStyle(
                                color: _text,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                height: 1.4,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (m.reimburseRows.isEmpty)
                            const Text(
                              'Không có người có net âm cần hoàn.',
                              style: TextStyle(color: _muted, fontSize: 14),
                            )
                          else
                            for (final r in m.reimburseRows) ...[
                              _reimburseCard(
                                name: r.name,
                                subtitle: r.subtitle,
                                amount: formatVnd(r.amountVnd),
                                initials: r.initials,
                              ),
                              const SizedBox(height: 16),
                            ],
                        ]),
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

  Widget _appBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back, color: _purple),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              'Tổng hợp trưởng nhóm',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _purple,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.4,
                letterSpacing: -0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _balanceCard(LeaderDashboardModel m) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment(0.29, -0.29),
          end: Alignment(0.71, 1.29),
          colors: [_purple, _indigo],
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3F4D44E3),
            blurRadius: 32,
            offset: Offset(0, 12),
            spreadRadius: -8,
          ),
        ],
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
                        'SỐ DƯ HIỆN TẠI (ứng − chi mục)',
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
                    Text(
                      formatVnd(m.balanceVnd, showSign: true),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        letterSpacing: -0.75,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white.withValues(alpha: 0.85),
                size: 28,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Divider(
              height: 1,
              thickness: 1,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Opacity(
                      opacity: 0.7,
                      child: Text(
                        'TỔNG ỨNG (PAYER)',
                        style: TextStyle(
                          color: const Color(0xFFDAD7FF),
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatVnd(m.totalThuVnd),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Opacity(
                      opacity: 0.7,
                      child: Text(
                        'TỔNG CHI',
                        style: TextStyle(
                          color: Color(0xFFDAD7FF),
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatVnd(m.totalChiVnd),
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _collectRowUi(CollectRowUi r, {bool isPendingStyle = false}) {
    final chip = switch (r.kind) {
      CollectPaymentUiKind.unpaid => _statusChip(
          bg: const Color(0xFFFFDAD6),
          fg: const Color(0xFF93000A),
          label: 'CHƯA TRẢ',
          bold: true,
        ),
      CollectPaymentUiKind.pending => _statusChip(
          bg: const Color(0xFFFFDDB8),
          fg: const Color(0xFF2A1700),
          label: 'ĐANG CHỜ',
          bold: true,
        ),
      CollectPaymentUiKind.done => _statusChip(
          bg: const Color(0xFF6BFF8F),
          fg: const Color(0xFF007432),
          label: 'ĐÃ XONG',
          bold: false,
        ),
    };
    return _whiteCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _avatarWithDot(
            initials: r.initials,
            dotColor: isPendingStyle ? const Color(0xFF684000) : _red,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.name,
                  style: const TextStyle(
                    color: _text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                chip,
              ],
            ),
          ),
          Text(
            formatVnd(r.amountVnd),
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: _red,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.56,
            ),
          ),
        ],
      ),
    );
  }

  Widget _collectDoneRowUi(CollectRowUi r) {
    return Opacity(
      opacity: 0.6,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F5),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _plainAvatar(initials: r.initials, muted: true),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.name,
                    style: const TextStyle(
                      color: _text,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6BFF8F),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'ĐÃ XONG',
                      style: TextStyle(
                        color: Color(0xFF007432),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              formatVnd(r.amountVnd),
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: _muted,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                height: 1.56,
                decoration: TextDecoration.lineThrough,
                decorationColor: _muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _collectHeader({required String countLabel}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Text(
          'Cần thu',
          style: TextStyle(
            color: _text,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            height: 1.4,
            letterSpacing: -0.5,
          ),
        ),
        Text(
          countLabel,
          style: const TextStyle(
            color: _muted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            height: 1.33,
          ),
        ),
      ],
    );
  }

  Widget _reimburseCard({
    required String name,
    required String subtitle,
    required String amount,
    required String initials,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: _green),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _plainAvatar(initials: initials, muted: false),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              color: _text,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              color: _muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      amount,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        color: _green,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.56,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _whiteCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: child,
    );
  }

  static Widget _statusChip({
    required Color bg,
    required Color fg,
    required String label,
    bool bold = false,
  }) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: fg,
            fontSize: 10,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            height: 1.5,
          ),
        ),
      ),
    );
  }

  static Widget _avatarWithDot({
    required String initials,
    required Color dotColor,
  }) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _border, width: 2),
                color: const Color(0xFFE2E3E4),
              ),
              child: Text(
                initials,
                style: const TextStyle(
                  color: Color(0xFF464555),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _plainAvatar({required String initials, required bool muted}) {
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: _border, width: 2),
        color: muted ? Colors.white : const Color(0xFFE2E3E4),
      ),
      child: Text(
        initials,
        style: TextStyle(
          color: muted ? _muted : const Color(0xFF464555),
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
