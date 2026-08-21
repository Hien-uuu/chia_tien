import 'package:chia_tien/domain/repositories/group_repository.dart';
import 'package:chia_tien/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class GroupNewScreen extends StatefulWidget {
  const GroupNewScreen({super.key});

  static const double phoneWidth = 390;
  static const double headerHeight = 68;

  @override
  State<GroupNewScreen> createState() => _GroupNewScreenState();
}

class _GroupNewScreenState extends State<GroupNewScreen> {
  final TextEditingController _nameController = TextEditingController();
  bool _saving = false;
  int _catIndex = 0;

  static const List<({String label, IconData icon})> _categories = [
    (label: 'DU LỊCH', icon: Icons.beach_access),
    (label: 'NHÀ CỬA', icon: Icons.home_outlined),
    (label: 'CẶP ĐÔI', icon: Icons.favorite_border_outlined),
    (label: 'KHÁC', icon: Icons.apps_outlined),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit(BuildContext context) async {
    setState(() => _saving = true);
    try {
      final gid = await context.read<GroupRepository>().createGroup(
            title: _nameController.text,
            categoryLabel: _categories[_catIndex].label,
          );
      if (context.mounted) Navigator.of(context).pop<String>(gid);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: GroupNewScreen.phoneWidth,
            child: Column(
              children: [
                SizedBox(
                  height: GroupNewScreen.headerHeight,
                  child: _TopBar(
                    onBack: () => Navigator.of(context).pop(),
                    onDone: _saving ? null : () => _submit(context),
                    saving: _saving,
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _AvatarWithEdit(),
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                        _GroupNameField(controller: _nameController),
                        const SizedBox(height: 24),
                        const _SectionLabel(title: 'PHÂN LOẠI'),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            for (var i = 0; i < _categories.length; i++)
                              GestureDetector(
                                onTap: () => setState(() => _catIndex = i),
                                child: _catIndex == i
                                    ? _CategoryChip.active(
                                        label: _categories[i].label,
                                        icon: _categories[i].icon,
                                      )
                                    : _CategoryChip(
                                        label: _categories[i].label,
                                        icon: _categories[i].icon,
                                      ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _CurrencyCard(),
                        const SizedBox(height: 24),
                        _InviteHeader(),
                        const SizedBox(height: 16),
                        _SearchBar(),
                        const SizedBox(height: 16),
                        Column(
                          children: const [
                            _MemberRow(
                              name: 'Minh Quân',
                              subtitle: '@minhquan_dev',
                              selected: false,
                              online: true,
                            ),
                            SizedBox(height: 8),
                            _MemberRow(
                              name: 'Thùy Dương',
                              subtitle: '0987 *** 456',
                              selected: false,
                            ),
                            SizedBox(height: 8),
                            _MemberRow(
                              name: 'Hoàng Nam',
                              subtitle: 'vừa mới mời',
                              selected: true,
                            ),
                          ],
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

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.onBack,
    required this.onDone,
    required this.saving,
  });

  final VoidCallback onBack;
  final VoidCallback? onDone;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      color: AppColors.surface,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(
              Icons.arrow_back,
              color: AppColors.textPrimary,
            ),
          ),
          const Expanded(
            child: Text(
              'Nhóm mới',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                height: 1.56,
                letterSpacing: -0.45,
              ),
            ),
          ),
          TextButton(
            onPressed: onDone,
            child: saving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.indigo,
                    ),
                  )
                : const Text(
                    'Xong',
                    style: TextStyle(
                      color: AppColors.indigo,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      height: 1.56,
                      letterSpacing: -0.45,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AvatarWithEdit extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 128,
      height: 128,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 128,
            height: 128,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F5),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                width: 2,
                color: const Color(0x4CC7C4D8),
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.group,
                size: 52,
                color: Color(0xFF777587),
              ),
            ),
          ),
          Positioned(
            right: -4,
            bottom: -4,
            child: Container(
              width: 39,
              height: 39,
              decoration: ShapeDecoration(
                gradient: const LinearGradient(
                  begin: Alignment(0.0, 0.0),
                  end: Alignment(1.0, 1.0),
                  colors: [
                    Color(0xFF3525CD),
                    Color(0xFF4F46E5),
                  ],
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                shadows: const [
                  BoxShadow(
                    color: Color(0x19000000),
                    blurRadius: 15,
                    offset: Offset(0, 10),
                    spreadRadius: -3,
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.edit,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupNameField extends StatelessWidget {
  const _GroupNameField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: 'Tên nhóm',
          hintStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          filled: true,
          fillColor: AppColors.borderLight,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF777587),
          fontSize: 14,
          fontWeight: FontWeight.w700,
          height: 1.43,
          letterSpacing: 1.40,
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.icon,
  }) : active = false;

  const _CategoryChip.active({
    required this.label,
    required this.icon,
  }) : active = true;

  final String label;
  final IconData icon;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final Color bg = active ? const Color(0xFF3525CD) : const Color(0xFFF3F4F5);
    final Color textColor = active ? Colors.white : const Color(0xFF464555);
    final Color iconColor = active ? Colors.white : const Color(0xFF464555);

    return Container(
      width: 76.5,
      height: 73,
      padding: const EdgeInsets.all(16),
      decoration: ShapeDecoration(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 18,
            color: iconColor,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textColor,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              height: 1.5,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrencyCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        shadows: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 30,
            offset: Offset(0, 8),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: ShapeDecoration(
                      color: const Color(0x336BFF8F),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Icon(
                      Icons.attach_money,
                      color: Color(0xFF006E2F),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      SizedBox(
                        width: 139,
                        child: Text(
                          'Loại tiền tệ',
                          style: TextStyle(
                            color: Color(0xFF191C1D),
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            height: 1.43,
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      SizedBox(
                        width: 138.79,
                        child: Text(
                          'Mặc định cho các khoản\nchi',
                          style: TextStyle(
                            color: Color(0xFF777587),
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            height: 1.33,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: ShapeDecoration(
                  color: const Color(0xFFF3F4F5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  children: [
                    const Text(
                      'VNĐ',
                      style: TextStyle(
                        color: Color(0xFF3525CD),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: const Color(0xFF3525CD).withOpacity(0.8),
                      size: 18,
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
}

class _InviteHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'THÊM THÀNH VIÊN',
          style: TextStyle(
            color: Color(0xFF777587),
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.43,
            letterSpacing: 1.40,
          ),
        ),
        const Text(
          'Mời qua link/QR',
          style: TextStyle(
            color: Color(0xFF3525CD),
            fontSize: 12,
            fontWeight: FontWeight.w700,
            height: 1.33,
          ),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: ShapeDecoration(
        color: const Color(0xFFF3F4F5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Tìm kiếm tên hoặc số điện thoại',
          hintStyle: const TextStyle(
            color: Color(0xFF777587),
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: Color(0xFF777587),
            size: 20,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.name,
    required this.subtitle,
    required this.selected,
    this.online = false,
  });

  final String name;
  final String subtitle;
  final bool selected;
  final bool online;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Stack(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBEBEB),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  if (online)
                    Positioned(
                      left: 22,
                      top: 3,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF006E2F),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 140,
                    child: Text(
                      name,
                      style: const TextStyle(
                        color: Color(0xFF191C1D),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.43,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF777587),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      height: 1.33,
                    ),
                  ),
                ],
              ),
            ],
          ),
          _SelectIndicator(selected: selected),
        ],
      ),
    );
  }
}

class _SelectIndicator extends StatelessWidget {
  const _SelectIndicator({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    if (selected) {
      return Container(
        width: 24,
        height: 24,
        decoration: const BoxDecoration(
          color: Color(0xFF3525CD),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        child: const Center(
          child: Icon(
            Icons.check,
            color: Colors.white,
            size: 16,
          ),
        ),
      );
    }

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        border: Border.all(
          width: 2,
          color: const Color(0xFFC7C4D8),
        ),
      ),
    );
  }
}

