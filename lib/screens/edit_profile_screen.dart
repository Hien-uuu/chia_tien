import 'dart:math' as math;

import 'package:chia_tien/domain/repositories/profile_repository.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Chỉnh sửa thông tin cá nhân — giao diện giống thêm bạn mới.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  static const double phoneWidth = 390;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _contactController;
  bool _saving = false;
  bool _loading = true;

  static const Color _purple = Color(0xFF3525CD);
  static const Color _indigo = Color(0xFF4F46E5);
  static const Color _bg = Color(0xFFF8F9FA);
  static const Color _text = Color(0xFF191C1D);
  static const Color _muted = Color(0xFF464555);
  static const Color _hint = Color(0xFF94A3B8);
  static const Color _field = Color(0xFFE1E3E4);
  static const Color _red = Color(0xFFBA1A1A);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _contactController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final profile = await context.read<ProfileRepository>().getLocalProfile();
    if (!mounted) return;
    if (profile != null) {
      if (profile.displayName.trim().isNotEmpty && profile.displayName != 'Bạn') {
        _nameController.text = profile.displayName;
      }
      final phone = profile.phone?.trim();
      final email = profile.email?.trim();
      if (phone != null && phone.isNotEmpty) {
        _contactController.text = phone;
      } else if (email != null && email.isNotEmpty) {
        _contactController.text = email;
      }
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: EditProfileScreen.phoneWidth,
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: _purple),
                  )
                : Column(
                    children: [
                      _appBar(context),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _avatarSection(),
                              const SizedBox(height: 40),
                              _labeledField(
                                labelSpans: const [
                                  TextSpan(
                                    text: 'TÊN CỦA BẠN ',
                                    style: TextStyle(
                                      color: _muted,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      height: 1.33,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  TextSpan(
                                    text: '*',
                                    style: TextStyle(
                                      color: _red,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                                controller: _nameController,
                                hint: 'Tên hiển thị khi chia sẻ QR',
                              ),
                              const SizedBox(height: 32),
                              _labeledField(
                                label: 'SỐ ĐIỆN THOẠI / EMAIL',
                                controller: _contactController,
                                hint: 'Liên hệ khi bạn bè quét mã của bạn',
                              ),
                              const SizedBox(height: 40),
                              _qrSection(),
                              const SizedBox(height: 32),
                              _infoCallout(),
                              const SizedBox(height: 120),
                            ],
                          ),
                        ),
                      ),
                      _saveBar(),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _appBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, color: _text),
          ),
          const Expanded(
            child: Text(
              'Thông tin cá nhân',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _text,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.4,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _avatarSection() {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                color: _field,
                shape: BoxShape.circle,
                border: Border.all(color: _bg, width: 4),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x19000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.person_outline,
                size: 56,
                color: Color(0xFF94A3B8),
              ),
            ),
            Positioned(
              right: -2,
              bottom: -2,
              child: Material(
                color: _indigo,
                shape: const CircleBorder(),
                elevation: 4,
                child: InkWell(
                  onTap: () {},
                  customBorder: const CircleBorder(),
                  child: const Padding(
                    padding: EdgeInsets.all(10),
                    child: Icon(
                      Icons.photo_camera_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Ảnh đại diện',
          style: TextStyle(
            color: _muted,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            height: 1.43,
          ),
        ),
      ],
    );
  }

  Widget _labeledField({
    String? label,
    List<InlineSpan>? labelSpans,
    required TextEditingController controller,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: labelSpans != null
              ? Text.rich(TextSpan(children: labelSpans))
              : Text(
                  label!,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    height: 1.33,
                    letterSpacing: 1.2,
                  ),
                ),
        ),
        TextField(
          controller: controller,
          style: const TextStyle(
            color: _text,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: _hint,
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
            filled: true,
            fillColor: _field,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          ),
        ),
      ],
    );
  }

  Widget _qrSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4),
          child: Text(
            'MÃ QR THANH TOÁN',
            style: TextStyle(
              color: _muted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.33,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 16),
        CustomPaint(
          foregroundPainter: _DashedRoundedRectPainter(
            color: const Color(0xFFC7C4D8),
            strokeWidth: 2,
            radius: 24,
            dashLength: 8,
            gapLength: 5,
          ),
          child: Material(
            color: const Color(0x7FF3F4F5),
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              onTap: () {},
              borderRadius: BorderRadius.circular(24),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 32),
                child: Column(
                  children: [
                    Icon(Icons.qr_code_2_rounded, color: _purple, size: 48),
                    SizedBox(height: 12),
                    Text(
                      'Tải lên mã QR thanh toán (sắp có)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _text,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoCallout() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0x7FEEF2FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: _indigo, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dùng để chia sẻ QR cá nhân',
                  style: TextStyle(
                    color: _purple,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: 1.43,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sau khi lưu, bạn có thể hiển thị mã QR thông tin (mã hóa) '
                  'để người dùng app quét thêm bạn nhanh. Người không dùng app '
                  'vẫn có thể nhập tay trong màn thêm bạn.',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    height: 1.63,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save(BuildContext context) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nhập tên của bạn.')),
      );
      return;
    }

    final raw = _contactController.text.trim();
    String? phone;
    String? email;
    if (raw.isNotEmpty) {
      if (raw.contains('@')) {
        email = raw;
      } else {
        phone = raw;
      }
    }

    setState(() => _saving = true);
    try {
      await context.read<ProfileRepository>().saveLocalProfile(
            displayName: name,
            phone: phone,
            email: email,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã lưu thông tin cá nhân.')),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _saveBar() {
    return Builder(
      builder: (context) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            border: Border(
              top: BorderSide(color: Colors.black.withValues(alpha: 0.05)),
            ),
          ),
          child: Material(
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: _saving ? null : () => _save(context),
              borderRadius: BorderRadius.circular(12),
              child: Ink(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_purple, _indigo],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_saving)
                        const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      else ...[
                        const Icon(
                          Icons.check_circle_outline,
                          color: Colors.white,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Lưu thông tin',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DashedRoundedRectPainter extends CustomPainter {
  _DashedRoundedRectPainter({
    required this.color,
    required this.strokeWidth,
    required this.radius,
    required this.dashLength,
    required this.gapLength,
  });

  final Color color;
  final double strokeWidth;
  final double radius;
  final double dashLength;
  final double gapLength;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final inset = strokeWidth / 2;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(inset, inset, size.width - strokeWidth, size.height - strokeWidth),
      Radius.circular(math.max(0, radius - inset)),
    );
    final path = Path()..addRRect(rect);
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        final end = math.min(d + dashLength, metric.length);
        canvas.drawPath(metric.extractPath(d, end), paint);
        d = end + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.radius != radius;
  }
}
