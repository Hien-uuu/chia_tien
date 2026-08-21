import 'package:flutter/material.dart';

class LeaveGroupStatusScreen extends StatelessWidget {
  const LeaveGroupStatusScreen({super.key});

  static const Color _bg = Color(0xFFF8F9FA);
  static const Color _purple = Color(0xFF3525CD);
  static const Color _indigo = Color(0xFF4F46E5);
  static const Color _text = Color(0xFF191C1D);
  static const Color _muted = Color(0xFF464555);
  static const Color _green = Color(0xFF006E2F);

  @override
  Widget build(BuildContext context) {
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
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _Timeline(),
                        const SizedBox(height: 24),
                        const _StatusNoticeCard(),
                        const SizedBox(height: 24),
                        const _FinalStateCard(),
                        const SizedBox(height: 28),
                        _BackHomeButton(
                          onTap: () => Navigator.of(context).maybePop(),
                        ),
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
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF8FAFC),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, color: LeaveGroupStatusScreen._purple),
          ),
          const Text(
            'Rời khỏi nhóm',
            style: TextStyle(
              color: LeaveGroupStatusScreen._purple,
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

class _Timeline extends StatelessWidget {
  const _Timeline();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Stack(
        children: [
          Positioned(
            left: 18,
            top: 20,
            child: Container(
              width: 2,
              height: 128,
              color: const Color(0x4DC7C4D8),
            ),
          ),
          Column(
            children: const [
              _TimelineItem(
                iconBg: LeaveGroupStatusScreen._green,
                icon: Icons.check,
                title: 'Đã gửi yêu cầu',
                subtitle: 'Yêu cầu của bạn đã được hệ thống ghi nhận',
                titleColor: LeaveGroupStatusScreen._text,
              ),
              SizedBox(height: 20),
              _TimelineItem(
                iconBg: LeaveGroupStatusScreen._purple,
                icon: Icons.hourglass_bottom_outlined,
                title: 'Đang chờ trưởng nhóm duyệt',
                subtitle: 'Đang kết nối với trưởng nhóm của bạn',
                titleColor: LeaveGroupStatusScreen._purple,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.iconBg,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.titleColor,
  });

  final Color iconBg;
  final IconData icon;
  final String title;
  final String subtitle;
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconBg,
            shape: BoxShape.circle,
            boxShadow: const [
              BoxShadow(
                color: Color(0x19000000),
                blurRadius: 10,
                offset: Offset(0, 8),
                spreadRadius: -6,
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: LeaveGroupStatusScreen._muted,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 1.43,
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

class _StatusNoticeCard extends StatelessWidget {
  const _StatusNoticeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.info_outline, color: LeaveGroupStatusScreen._purple, size: 16),
              SizedBox(width: 8),
              Text(
                'THÔNG BÁO TRẠNG THÁI',
                style: TextStyle(
                  color: Color(0xB2464555),
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                  height: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Yêu cầu của bạn đã được gửi tới\n'
            'trưởng nhóm. Chúng tôi sẽ\n'
            'thông báo khi yêu cầu được\n'
            'duyệt.',
            style: TextStyle(
              color: LeaveGroupStatusScreen._text,
              fontSize: 18,
              fontWeight: FontWeight.w400,
              height: 1.63,
            ),
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: const Color(0x33C7C4D8)),
          const SizedBox(height: 18),
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'THỜI GIAN GỬI',
                      style: TextStyle(
                        color: Color(0x99464555),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                        height: 1.5,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '14:30, 24/05/2024',
                      style: TextStyle(
                        color: LeaveGroupStatusScreen._text,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.calendar_today_outlined,
                  color: LeaveGroupStatusScreen._purple,
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FinalStateCard extends StatelessWidget {
  const _FinalStateCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0x196BFF8F),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x334AE176)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: Color(0xFF6BFF8F),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check,
              color: LeaveGroupStatusScreen._green,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TRẠNG THÁI CUỐI',
                  style: TextStyle(
                    color: LeaveGroupStatusScreen._green,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Bạn đã rời nhóm thành công',
                  style: TextStyle(
                    color: LeaveGroupStatusScreen._text,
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
    );
  }
}

class _BackHomeButton extends StatelessWidget {
  const _BackHomeButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment(0, 0.5),
                end: Alignment(1, 0.5),
                colors: [
                  LeaveGroupStatusScreen._purple,
                  LeaveGroupStatusScreen._indigo,
                ],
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
            child: const Center(
              child: Text(
                'Quay lại trang chủ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
