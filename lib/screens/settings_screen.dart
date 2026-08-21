import 'package:chia_tien/domain/entities/friend_entity.dart';
import 'package:chia_tien/domain/repositories/profile_repository.dart';
import 'package:chia_tien/presentation/providers/theme_provider.dart';
import 'package:chia_tien/theme/clay_tokens.dart';
import 'package:chia_tien/widgets/clay/clay_header.dart';
import 'package:chia_tien/widgets/clay/clay_surface.dart';
import 'package:chia_tien/widgets/clay/clay_tab_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/app_bottom_nav.dart';
import 'activity_screen.dart';
import 'edit_profile_screen.dart';
import 'friends_screen.dart';
import 'group_list_screen.dart';

/// Cài đặt / Tài khoản — hồ sơ, thông báo, chia sẻ LAN, xuất dữ liệu, v.v.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.versionLabel = 'PHIÊN BẢN 1.0.0',
  });

  final String versionLabel;

  static const double phoneWidth = 390;
  static const Color _purple = Color(0xFF3525CD);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  LocalProfileEntity? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final repo = context.read<ProfileRepository>();
    await repo.ensureLocalProfile();
    final p = await repo.getLocalProfile();
    if (mounted) {
      setState(() {
        _profile = p;
        _loading = false;
      });
    }
  }

  Future<void> _openEditProfile() async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const EditProfileScreen(),
      ),
    );
    if (ok == true) await _loadProfile();
  }

  String get _displayName {
    final n = _profile?.displayName.trim() ?? '';
    if (n.isEmpty || n == 'Bạn') return 'Chưa đặt tên';
    return n;
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTokens.of(context);
    final initials = _initialsFromName(_displayName);
    final isDark = context.watch<ThemeProvider>().isDark;

    return ClayTabScaffold(
      phoneWidth: SettingsScreen.phoneWidth,
      activeIndex: 3,
      onNavTap: (i) {
        if (i == 0) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const GroupListScreen(),
            ),
          );
        } else if (i == 1) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const FriendsScreen(),
            ),
          );
        } else if (i == 2) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const ActivityScreen(),
            ),
          );
        }
      },
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ClayHeader(title: 'Cài đặt', centerTitle: false),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(
                bottom: AppBottomNav.navHeight + 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                            if (_loading)
                              const Padding(
                                padding: EdgeInsets.all(32),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: SettingsScreen._purple,
                                  ),
                                ),
                              )
                            else
                              _profileSection(
                                initials: initials,
                                displayName: _displayName,
                                onEdit: _openEditProfile,
                              ),
                            const SizedBox(height: 32),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              child: Column(
                                children: [
                                  _SettingsCard(
                                    children: [
                                      _SettingsTile(
                                        icon: Icons.dark_mode_outlined,
                                        label: 'Giao diện tối',
                                        trailing: Switch.adaptive(
                                          value: isDark,
                                          activeTrackColor: clay.primary,
                                          onChanged: (_) {
                                            context.read<ThemeProvider>().toggle();
                                          },
                                        ),
                                        onTap: () {
                                          context.read<ThemeProvider>().toggle();
                                        },
                                      ),
                                      _SettingsTile(
                                        icon: Icons.person_outline,
                                        label: 'Chỉnh sửa thông tin cá nhân',
                                        onTap: _openEditProfile,
                                      ),
                                      _SettingsTile(
                                        icon: Icons.notifications_outlined,
                                        label: 'Thông báo',
                                        onTap: () {},
                                      ),
                                      _SettingsTile(
                                        icon: Icons.qr_code_2_outlined,
                                        label: 'Chia sẻ LAN (xem nhóm)',
                                        onTap: () {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Mở nhóm → menu → Chia sẻ để bật QR cho thành viên.',
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  _SettingsCard(
                                    children: [
                                      _SettingsTile(
                                        icon: Icons.file_download_outlined,
                                        label: 'Xuất dữ liệu',
                                        onTap: () {},
                                      ),
                                      _SettingsTile(
                                        icon: Icons.shield_outlined,
                                        label: 'Quyền riêng tư',
                                        onTap: () {},
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  _SettingsCard(
                                    children: [
                                      _SettingsTile(
                                        icon: Icons.info_outline,
                                        label: 'Giới thiệu',
                                        onTap: () {},
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),
                  Text(
                    widget.versionLabel,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: clay.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      height: 1.33,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'MADE WITH CARE IN VIETNAM',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: clay.textMuted.withValues(alpha: 0.7),
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileSection({
    required String initials,
    required String displayName,
    required VoidCallback onEdit,
  }) {
    return Builder(
      builder: (context) {
        final clay = ClayTokens.of(context);
        return Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                ClaySurface(
                  width: 96,
                  height: 96,
                  borderRadius: BorderRadius.circular(48),
                  color: clay.surfaceRecessed,
                  child: Text(
                    initials,
                    style: TextStyle(
                      color: clay.textSecondary,
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: ClaySurface(
                    width: 32,
                    height: 32,
                    borderRadius: BorderRadius.circular(16),
                    gradient: clay.primaryGradient,
                    onTap: onEdit,
                    child: const Icon(
                      Icons.edit_outlined,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              displayName,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: clay.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                height: 1.33,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.cloud_off_outlined,
                  size: 18,
                  color: clay.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Dữ liệu lưu trên thiết bị',
                  style: TextStyle(
                    color: clay.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 1.43,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ClaySurface(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      borderRadius: BorderRadius.circular(28),
      child: Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                color: ClayTokens.of(context).textMuted.withValues(alpha: 0.2),
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final clay = ClayTokens.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ClaySurface(
                width: 40,
                height: 40,
                borderRadius: BorderRadius.circular(12),
                color: clay.activeTabBg.withValues(alpha: 0.6),
                variant: ClayVariant.flat,
                child: Icon(icon, color: clay.primary, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: clay.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                ),
              ),
              trailing ??
                  Icon(
                    Icons.chevron_right,
                    color: clay.textMuted,
                    size: 22,
                  ),
            ],
          ),
        ),
      ),
    );
  }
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
