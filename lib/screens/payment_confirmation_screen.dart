import 'package:flutter/material.dart';

/// Xác nhận thanh toán giữa người báo trả và trưởng nhóm (hoặc người nhận).
class PaymentConfirmationScreen extends StatelessWidget {
  const PaymentConfirmationScreen({
    super.key,
    required this.senderName,
    required this.receiverName,
    required this.amountDisplay,
    this.transactionTitle = 'Tiền villa Đà Lạt 3N2Đ',
    this.groupName = 'Đà Lạt Chill 2024',
    this.reportedDate = '15 Tháng 5, 2024',
    this.receiverIsLeader = true,
  });

  final String senderName;
  final String receiverName;
  /// Ví dụ: "1.450.000" hoặc "30k"
  final String amountDisplay;
  final String transactionTitle;
  final String groupName;
  final String reportedDate;
  final bool receiverIsLeader;

  static const double _phoneWidth = 390;
  static const Color _purple = Color(0xFF3525CD);
  static const Color _indigo = Color(0xFF4F46E5);
  static const Color _bg = Color(0xFFF8F9FA);
  static const Color _text = Color(0xFF191C1D);
  static const Color _label = Color(0xFF777587);
  static const Color _subtle = Color(0xFF464555);
  static const Color _green = Color(0xFF006E2F);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: _phoneWidth,
            child: Column(
              children: [
                _appBar(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _amountHeader(),
                        const SizedBox(height: 40),
                        _participantFlow(context),
                        const SizedBox(height: 32),
                        _detailsCard(),
                        const SizedBox(height: 24),
                        _infoBox(),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
                _bottomActions(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _appBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, color: _purple),
          ),
          const Expanded(
            child: Text(
              'Xác nhận thanh toán',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _purple,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.4,
                letterSpacing: -0.5,
              ),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.help_outline, color: _purple),
          ),
        ],
      ),
    );
  }

  Widget _amountHeader() {
    return Column(
      children: [
        const Text(
          'SỐ TIỀN THANH TOÁN',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _label,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            height: 1.43,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              amountDisplay,
              style: const TextStyle(
                color: _text,
                fontSize: 36,
                fontWeight: FontWeight.w700,
                height: 1.11,
                letterSpacing: -0.9,
              ),
            ),
            const SizedBox(width: 4),
            const Text(
              'VND',
              style: TextStyle(
                color: _purple,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _participantFlow(BuildContext context) {
    final sInit = _initialsFromName(senderName);
    final rInit = _initialsFromName(receiverName);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _PersonColumn(
              initials: sInit,
              label: 'NGƯỜI BÁO TRẢ',
              name: senderName,
              labelColor: _label,
              avatarPaddingColor: const Color(0xFFF3F4F5),
              showLeaderStar: false,
            ),
          ),
          SizedBox(
            width: 56,
            child: _ArrowConnector(),
          ),
          Expanded(
            child: _PersonColumn(
              initials: rInit,
              label: receiverIsLeader
                  ? 'NGƯỜI NHẬN (TRƯỞNG NHÓM)'
                  : 'NGƯỜI NHẬN',
              name: receiverName,
              labelColor: receiverIsLeader ? _purple : _label,
              avatarPaddingColor: const Color(0x193525CD),
              showLeaderStar: receiverIsLeader,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailsCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x26C7C4D8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F4D44E3),
            blurRadius: 32,
            offset: Offset(0, 12),
            spreadRadius: -8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CHI TIẾT GIAO DỊCH',
            style: TextStyle(
              color: _label,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              height: 1.43,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          _detailRow('Nội dung', transactionTitle),
          const SizedBox(height: 16),
          _detailRow('Nhóm', groupName),
          const SizedBox(height: 16),
          _detailRow('Ngày báo trả', reportedDate),
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: LayoutBuilder(
              builder: (context, c) {
                return CustomPaint(
                  size: Size(c.maxWidth, 1),
                  painter: _DottedLinePainter(color: const Color(0x4CC7C4D8)),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'Trạng thái',
                style: TextStyle(
                  color: _subtle,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1.43,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0x266BFF8F),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: _green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'ĐANG CHỜ XÁC NHẬN',
                      style: TextStyle(
                        color: _green,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                        letterSpacing: 0.55,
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

  static Widget _detailRow(String left, String right) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            left,
            style: const TextStyle(
              color: _subtle,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.43,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            right,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: _text,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.43,
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoBox() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F5),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0C000000),
                  blurRadius: 2,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: const Icon(Icons.info_outline, color: _purple, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: const TextStyle(
                  color: _subtle,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  height: 1.63,
                ),
                children: [
                  const TextSpan(
                    text:
                        'Sau khi bạn nhấn xác nhận, thông báo sẽ được gửi tới ',
                  ),
                  TextSpan(
                    text: receiverName,
                    style: const TextStyle(
                      color: _text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const TextSpan(
                    text:
                        ' để đối soát. Số dư của bạn trong nhóm sẽ được cập nhật ngay lập tức.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomActions(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      decoration: const BoxDecoration(
        color: _bg,
        boxShadow: [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: const Color(0xFFE7E8E9),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: () => Navigator.of(context).maybePop(),
                borderRadius: BorderRadius.circular(16),
                child: const SizedBox(
                  height: 54,
                  child: Center(
                    child: Text(
                      'Hủy bỏ',
                      style: TextStyle(
                        color: _text,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Material(
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: () => Navigator.of(context).maybePop(),
                borderRadius: BorderRadius.circular(16),
                child: Ink(
                  height: 54,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment(0.38, -0.38),
                      end: Alignment(0.62, 1.38),
                      colors: [_purple, _indigo],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x4C4D44E3),
                        blurRadius: 32,
                        offset: Offset(0, 12),
                        spreadRadius: -8,
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Xác nhận',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(
                        Icons.check_circle_outline,
                        color: Colors.white,
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonColumn extends StatelessWidget {
  const _PersonColumn({
    required this.initials,
    required this.label,
    required this.name,
    required this.labelColor,
    required this.avatarPaddingColor,
    required this.showLeaderStar,
  });

  final String initials;
  final String label;
  final String name;
  final Color labelColor;
  final Color avatarPaddingColor;
  final bool showLeaderStar;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: avatarPaddingColor,
                shape: BoxShape.circle,
              ),
              child: Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFFE2E3E4),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x0C000000),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: Color(0xFF464555),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (showLeaderStar)
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: PaymentConfirmationScreen._purple,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.star_rounded,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: labelColor,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            height: 1.5,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: PaymentConfirmationScreen._text,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.43,
          ),
        ),
      ],
    );
  }
}

class _ArrowConnector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -40,
            right: -40,
            top: 36,
            child: Container(
              height: 2,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0x003525CD),
                    Color(0x4C3525CD),
                    Color(0x003525CD),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0C000000),
                  blurRadius: 2,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: const Icon(
              Icons.trending_flat,
              color: PaymentConfirmationScreen._purple,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}

class _DottedLinePainter extends CustomPainter {
  _DottedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const dashWidth = 4.0;
    const dashSpace = 3.0;
    double startX = 0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

String _initialsFromName(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.length >= 2 &&
      parts[0].isNotEmpty &&
      parts[1].isNotEmpty) {
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
  if (parts.isNotEmpty && parts[0].length >= 2) {
    return parts[0].substring(0, 2).toUpperCase();
  }
  if (parts.isNotEmpty && parts[0].isNotEmpty) {
    return parts[0].substring(0, 1).toUpperCase();
  }
  return '?';
}
