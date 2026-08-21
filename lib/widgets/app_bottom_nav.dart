import 'package:chia_tien/theme/clay_tokens.dart';
import 'package:chia_tien/widgets/clay/clay_surface.dart';
import 'package:flutter/material.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.phoneWidth,
    required this.activeIndex,
    this.onItemTap,
  });

  final double phoneWidth;
  final int activeIndex;
  final ValueChanged<int>? onItemTap;

  static const double navHeight = 68;

  @override
  Widget build(BuildContext context) {
    final clay = ClayTokens.of(context);

    void tap(int index) {
      onItemTap?.call(index);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClaySurface(
        color: clay.navDock,
        borderRadius: BorderRadius.circular(28),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _NavItem(
              icon: Icons.group_outlined,
              label: 'NHÓM',
              active: activeIndex == 0,
              clay: clay,
              onTap: () => tap(0),
            ),
            _NavItem(
              icon: Icons.person_add_alt_1_outlined,
              label: 'BẠN BÈ',
              active: activeIndex == 1,
              clay: clay,
              onTap: () => tap(1),
            ),
            _NavItem(
              icon: Icons.history_rounded,
              label: 'HOẠT ĐỘNG',
              active: activeIndex == 2,
              clay: clay,
              onTap: () => tap(2),
            ),
            _NavItem(
              icon: Icons.account_circle_outlined,
              label: 'TÀI KHOẢN',
              active: activeIndex == 3,
              clay: clay,
              onTap: () => tap(3),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.clay,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final ClayTokens clay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? clay.primary : clay.textMuted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: active ? clay.activeTabBg : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 9,
                fontWeight: FontWeight.w600,
                height: 1.4,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
