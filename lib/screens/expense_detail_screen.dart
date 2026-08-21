import 'package:chia_tien/data/formatting.dart';
import 'package:chia_tien/data/models/ledger_models.dart';
import 'package:chia_tien/domain/repositories/ledger_repository.dart';
import 'package:chia_tien/domain/repositories/share_view_repository.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'payment_confirmation_screen.dart';

/// Chi tiết một khoản chi — Hive (chủ) hoặc snapshot read-only (thành viên).
class ExpenseDetailScreen extends StatelessWidget {
  const ExpenseDetailScreen({
    super.key,
    required this.groupId,
    required this.expenseId,
    this.snapshotId,
    this.readOnly = false,
  });

  final String groupId;
  final String expenseId;
  final String? snapshotId;
  final bool readOnly;

  bool get _viewMode => readOnly || snapshotId != null;

  static const double _phoneWidth = 390;

  static const Color _purple = Color(0xFF3525CD);
  static const Color _bg = Color(0xFFF8F9FA);
  static const Color _text = Color(0xFF191C1D);
  static const Color _muted = Color(0xFF464555);
  static const Color _green = Color(0xFF006E2F);
  static const Color _greenBadge = Color(0xFF6BFF8F);
  static const Color _red = Color(0xFFBA1A1A);

  static String _activityDate(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    return '${d.day} tháng ${d.month},\n${d.year}';
  }

  static String _activityTime(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    var h = d.hour;
    final m = d.minute.toString().padLeft(2, '0');
    final pm = h >= 12;
    if (h == 0) {
      h = 12;
    } else if (h > 12) {
      h -= 12;
    }
    return '$h:$m ${pm ? 'CH' : 'SA'}';
  }

  static String _counterpartyForDebtor(List<ExpenseMemberNetRowVm> nets) {
    final lenders = nets.where((n) => n.netVnd < 0).toList();
    if (lenders.isNotEmpty) return lenders.first.displayName;
    return 'Người trả';
  }

  static String _counterpartyForLender(List<ExpenseMemberNetRowVm> nets) {
    final debtors = nets.where((n) => n.netVnd > 0).toList();
    if (debtors.isNotEmpty) return debtors.first.displayName;
    return 'Thành viên';
  }

  @override
  Widget build(BuildContext context) {
    final ledger = context.read<LedgerRepository>();
    final shareView = context.read<ShareViewRepository>();
    final sid = snapshotId;
    return FutureBuilder<ExpenseDetailVm>(
      future: sid != null
          ? shareView.loadExpenseDetail(snapshotId: sid, expenseId: expenseId)
          : ledger.loadExpenseDetail(groupId: groupId, expenseId: expenseId),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return Scaffold(
            backgroundColor: _bg,
            body: SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back, color: _purple),
                    ),
                    const SizedBox(height: 16),
                    const CircularProgressIndicator(color: _purple),
                  ],
                ),
              ),
            ),
          );
        }
        if (snap.hasError || !snap.hasData) {
          return Scaffold(
            backgroundColor: _bg,
            appBar: AppBar(
              backgroundColor: _bg,
              foregroundColor: _purple,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              title: const Text('Lỗi'),
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  snap.error?.toString() ?? 'Không tải được chi tiêu.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        final d = snap.data!;
        return Scaffold(
          backgroundColor: _bg,
          body: SafeArea(
            child: Center(
              child: SizedBox(
                width: _phoneWidth,
                child: Column(
                  children: [
                    _appBar(context, title: d.title),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _categoryTag(d.categoryLabel),
                            const SizedBox(height: 16),
                            Text(
                              formatVnd(d.amountTotalVnd),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: _text,
                                fontSize: 36,
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                                letterSpacing: -0.8,
                              ),
                            ),
                            const SizedBox(height: 24),
                            _payerCard(d),
                            const SizedBox(height: 24),
                            _splitSection(d),
                            const SizedBox(height: 24),
                            const Text(
                              'CHI TIẾT TỪNG THÀNH VIÊN',
                              style: TextStyle(
                                color: _muted,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                height: 1.5,
                                letterSpacing: 1.6,
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (d.memberNets.isEmpty)
                              Text(
                                d.acceptedCount == 0
                                    ? 'Chưa có thành viên chấp nhận chia phần này.'
                                    : 'Không có dữ liệu chia.',
                                style: const TextStyle(
                                  color: _muted,
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              )
                            else
                              for (var i = 0; i < d.memberNets.length; i++) ...[
                                if (i > 0) const SizedBox(height: 12),
                                _memberNetCard(
                                  context,
                                  d.memberNets[i],
                                  d.memberNets,
                                ),
                              ],
                            const SizedBox(height: 24),
                            _activityBox(d),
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

  Widget _appBar(BuildContext context, {required String title}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, color: _purple),
          ),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _text,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                height: 1.56,
                letterSpacing: -0.45,
              ),
            ),
          ),
          if (!_viewMode)
            IconButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Sửa mục chi sẽ có trong bản sau.')),
                );
              },
              icon: const Icon(Icons.edit_outlined, color: _purple),
            )
          else
            const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _categoryTag(String label) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFE7E8E9),
          borderRadius: BorderRadius.circular(9999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.receipt_long_outlined, size: 18, color: _purple),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: _muted,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.5,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _payerCard(ExpenseDetailVm d) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1E4D44E3),
            blurRadius: 32,
            offset: Offset(0, 12),
            spreadRadius: -8,
          ),
        ],
      ),
      child: d.payers.isEmpty
          ? const Text(
              'Chưa ghi người trả.',
              style: TextStyle(color: _muted, fontSize: 15),
            )
          : Column(
              children: [
                for (var i = 0; i < d.payers.length; i++) ...[
                  if (i > 0) const Divider(height: 24),
                  _payerRow(
                    name: d.payers[i].displayName,
                    amount: formatVnd(d.payers[i].amountVnd),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _payerRow({required String name, required String amount}) {
    return Row(
      children: [
        Container(
          width: 35,
          height: 35,
          decoration: const BoxDecoration(
            color: Color(0xFFEBEBEB),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            name,
            style: const TextStyle(
              color: _text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.5,
            ),
          ),
        ),
        Text(
          amount,
          style: const TextStyle(
            color: _text,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _splitSection(ExpenseDetailVm d) {
    final n = d.acceptedCount.clamp(0, 12);
    final filled = n == 0 ? 0 : (n >= 3 ? (n / 3).ceil().clamp(1, n) : 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              d.splitMode == 'equal' ? 'Chia đều' : 'Chia phần',
              style: const TextStyle(
                color: _text,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                height: 1.5,
              ),
            ),
            Text(
              d.splitSummaryLine,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: _purple,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: 16,
          decoration: BoxDecoration(
            color: const Color(0xFFE1E3E4),
            borderRadius: BorderRadius.circular(9999),
          ),
          clipBehavior: Clip.antiAlias,
          child: n == 0
              ? const SizedBox.expand()
              : Row(
                  children: List.generate(n, (i) {
                    final isLast = i == n - 1;
                    return Expanded(
                      child: Container(
                        height: 16,
                        decoration: BoxDecoration(
                          color: i < filled ? _purple : Colors.white,
                          border: Border(
                            right: isLast
                                ? BorderSide.none
                                : BorderSide(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    width: 1,
                                  ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
        ),
      ],
    );
  }

  Widget _memberNetCard(
    BuildContext context,
    ExpenseMemberNetRowVm row,
    List<ExpenseMemberNetRowVm> all,
  ) {
    if (row.netVnd < 0) {
      return _lenderCard(
        context,
        name: row.displayName,
        amount: formatVnd(-row.netVnd),
        other: _counterpartyForLender(all),
        interactive: !_viewMode,
      );
    }
    if (row.netVnd > 0) {
      return _debtorCard(
        context,
        name: row.displayName,
        amount: formatVnd(row.netVnd),
        other: _counterpartyForDebtor(all),
        interactive: !_viewMode,
      );
    }
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFFEBEBEB),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                row.displayName,
                style: const TextStyle(
                  color: _text,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                ),
              ),
            ),
            const Text(
              'Cân bằng',
              style: TextStyle(
                color: _muted,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openPaymentConfirm(
    BuildContext context, {
    required String senderName,
    required String receiverName,
    required String amountDisplay,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PaymentConfirmationScreen(
          senderName: senderName,
          receiverName: receiverName,
          amountDisplay: amountDisplay,
        ),
      ),
    );
  }

  Widget _lenderCard(
    BuildContext context, {
    required String name,
    required String amount,
    required String other,
    bool interactive = true,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: interactive
            ? () => _openPaymentConfirm(
                  context,
                  senderName: name,
                  receiverName: other,
                  amountDisplay: amount,
                )
            : null,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              _avatarWithCheck(),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                    const Text(
                      'Cho mượn (đã trả hơn phần)',
                      style: TextStyle(
                        color: _green,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    amount,
                    style: const TextStyle(
                      color: _green,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    ),
                  ),
                  const Text(
                    'Nhận lại',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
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

  Widget _avatarWithCheck() {
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Color(0xFFEBEBEB),
              shape: BoxShape.circle,
            ),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: _greenBadge,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.check, size: 12, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _debtorCard(
    BuildContext context, {
    required String name,
    required String amount,
    required String other,
    bool interactive = true,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: interactive
            ? () => _openPaymentConfirm(
                  context,
                  senderName: name,
                  receiverName: other,
                  amountDisplay: amount,
                )
            : null,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0xFFEBEBEB),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                    const Text(
                      'Phải trả thêm (trong mục này)',
                      style: TextStyle(
                        color: _red,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    amount,
                    style: const TextStyle(
                      color: _red,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    ),
                  ),
                  Text(
                    'Nhắc nhở',
                    style: TextStyle(
                      color: _purple,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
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

  Widget _activityBox(ExpenseDetailVm d) {
    final note = d.note?.trim();
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'THÔNG TIN HOẠT ĐỘNG',
            style: TextStyle(
              color: _muted,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.5,
              letterSpacing: 1.6,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ngày',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _activityDate(d.createdAtMs),
                      style: const TextStyle(
                        color: _text,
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Thời gian',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _activityTime(d.createdAtMs),
                      style: const TextStyle(
                        color: _text,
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
          if (note != null && note.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Ghi chú',
              style: TextStyle(
                color: _muted,
                fontSize: 16,
                fontWeight: FontWeight.w400,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              note,
              style: const TextStyle(
                color: _text,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
