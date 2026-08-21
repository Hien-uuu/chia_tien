import 'package:chia_tien/domain/repositories/ledger_repository.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'leave_group_status_screen.dart';

Future<bool> _leaveEligibility(LedgerRepository ledger, String groupId) async {
  final mid = await ledger.resolveViewerMemberId(groupId);
  if (mid == null) return false;
  return ledger.memberMayRequestLeaveOrdinary(groupId: groupId, memberId: mid);
}

class LeaveGroupScreen extends StatelessWidget {
  const LeaveGroupScreen({
    super.key,
    required this.groupId,
  });

  final String groupId;

  static const Color _bg = Color(0xFFF8F9FA);
  static const Color _purple = Color(0xFF3525CD);
  static const Color _indigo = Color(0xFF4F46E5);
  static const Color _text = Color(0xFF191C1D);
  static const Color _muted = Color(0xFF777587);
  static const Color _subtle = Color(0xFF464555);
  static const Color _green = Color(0xFF007432);
  static const Color _red = Color(0xFF93000A);

  @override
  Widget build(BuildContext context) {
    final ledger = context.read<LedgerRepository>();
    return FutureBuilder<bool>(
      future: _leaveEligibility(ledger, groupId),
      builder: (context, snap) {
        final eligible = snap.data ?? false;
        final loading = snap.connectionState != ConnectionState.done;
        return Scaffold(
          backgroundColor: _bg,
          body: SafeArea(
            child: Center(
              child: SizedBox(
                width: 390,
                child: Column(
                  children: [
                    _Header(onBack: () => Navigator.of(context).maybePop()),
                    Expanded(
                      child: loading
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: _purple,
                              ),
                            )
                          : SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'ĐIỀU KIỆN TẤT TOÁN',
                                    style: TextStyle(
                                      color: _muted,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      height: 1.5,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Để rời khỏi nhóm, bạn cần\n'
                                    'đảm bảo không còn vướng\n'
                                    'mắc tài chính nào.',
                                    style: TextStyle(
                                      color: _text,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                      height: 1.25,
                                      letterSpacing: -0.24,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  const Text(
                                    'Theo đặc tả: chỉ khi bạn chưa từng xuất hiện\n'
                                    '(ứng viên / payer / participant) trong bất kỳ\n'
                                    'mục chi nào của nhóm.',
                                    style: TextStyle(
                                      color: _subtle,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      height: 1.63,
                                    ),
                                  ),
                                  const SizedBox(height: 28),
                                  _StatusCard(eligible: eligible),
                                  const SizedBox(height: 16),
                                  const _ActivitySummaryCard(),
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

class _Header extends StatelessWidget {
  const _Header({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8FAFC),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, color: LeaveGroupScreen._purple),
          ),
          const Text(
            'Rời khỏi nhóm',
            style: TextStyle(
              color: LeaveGroupScreen._purple,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.56,
              letterSpacing: -0.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.eligible});

  final bool eligible;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x26C7C4D8)),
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: eligible
                            ? const Color(0x336BFF8F)
                            : const Color(0x66FFDAD6),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        eligible ? 'TRẠNG THÁI: HỢP LỆ' : 'TRẠNG THÁI: CHƯA ĐẠT',
                        style: TextStyle(
                          color: eligible
                              ? LeaveGroupScreen._green
                              : LeaveGroupScreen._red,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      eligible ? 'Bạn đủ điều kiện' : 'Bạn chưa đủ điều kiện',
                      style: const TextStyle(
                        color: LeaveGroupScreen._text,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: eligible
                      ? const Color(0xFF6BFF8F)
                      : const Color(0xFFFFDAD6),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  eligible ? Icons.check_circle : Icons.error,
                  color: eligible ? LeaveGroupScreen._green : LeaveGroupScreen._red,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (eligible) ...[
            const Text(
              'Mọi tài khoản của bạn đã được đối soát sạch sẽ. '
              'Bạn có thể rời nhóm ngay bây giờ.',
              style: TextStyle(
                color: LeaveGroupScreen._subtle,
                fontSize: 13,
                fontStyle: FontStyle.italic,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
          ] else ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0x33FFDAD6),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.error_outline, color: LeaveGroupScreen._red, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Bạn vẫn còn khoản nợ chưa thanh toán hoặc đang tham gia '
                      'vào một khoản chi tiêu chưa chốt.',
                      style: TextStyle(
                        color: LeaveGroupScreen._red,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: eligible
                  ? () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const LeaveGroupStatusScreen(),
                        ),
                      );
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: eligible ? LeaveGroupScreen._purple : const Color(0xFFE1E3E4),
                disabledBackgroundColor: const Color(0xFFE1E3E4),
                foregroundColor: Colors.white,
                disabledForegroundColor: const Color(0xFF777587),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
                elevation: 0,
              ),
              child: const Text(
                'Gửi yêu cầu rời nhóm',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                ),
              ),
            ),
          ),
          if (!eligible) ...[
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Vui lòng thanh toán hết nợ để mở khóa tính năng này',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: LeaveGroupScreen._subtle,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActivitySummaryCard extends StatelessWidget {
  const _ActivitySummaryCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F5),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TÓM TẮT HOẠT ĐỘNG HIỆN TẠI',
            style: TextStyle(
              color: LeaveGroupScreen._muted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.5,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: 18),
          _MetricProgress(
            title: 'Khoản chi chờ chốt',
            value: '2 / 5',
            fraction: 0.4,
            color: LeaveGroupScreen._purple,
            gradient: true,
          ),
          SizedBox(height: 18),
          _MetricProgress(
            title: 'Số dư cá nhân',
            value: '-\$240.00',
            fraction: 0.78,
            color: LeaveGroupScreen._red,
          ),
        ],
      ),
    );
  }
}

class _MetricProgress extends StatelessWidget {
  const _MetricProgress({
    required this.title,
    required this.value,
    required this.fraction,
    required this.color,
    this.gradient = false,
  });

  final String title;
  final String value;
  final double fraction;
  final Color color;
  final bool gradient;

  @override
  Widget build(BuildContext context) {
    final bool negative = value.startsWith('-');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: LeaveGroupScreen._subtle,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color: negative ? LeaveGroupScreen._red : LeaveGroupScreen._text,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                height: 1.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 8,
            child: Stack(
              children: [
                Container(color: const Color(0xFFE1E3E4)),
                FractionallySizedBox(
                  widthFactor: fraction.clamp(0.0, 1.0),
                  alignment: Alignment.centerLeft,
                  child: Container(
                    decoration: gradient
                        ? const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment(0.23, -3.22),
                              end: Alignment(0.77, 4.22),
                              colors: [
                                LeaveGroupScreen._purple,
                                LeaveGroupScreen._indigo,
                              ],
                            ),
                          )
                        : BoxDecoration(color: color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
