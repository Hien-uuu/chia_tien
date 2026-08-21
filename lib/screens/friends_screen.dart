import 'package:chia_tien/domain/entities/friend_entity.dart';
import 'package:chia_tien/domain/repositories/friend_invite_repository.dart';
import 'package:chia_tien/domain/repositories/friend_repository.dart';
import 'package:chia_tien/theme/clay_tokens.dart';
import 'package:chia_tien/widgets/clay/clay_header.dart';
import 'package:chia_tien/widgets/clay/clay_icon_button.dart';
import 'package:chia_tien/widgets/clay/clay_surface.dart';
import 'package:chia_tien/widgets/clay/clay_tab_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/app_bottom_nav.dart';
import 'activity_screen.dart';
import 'add_friend_screen.dart';
import 'friend_incoming_invites_screen.dart';
import 'friend_qr_scan_screen.dart';
import 'friend_qr_show_screen.dart';
import 'settings_screen.dart';
import 'group_list_screen.dart';

/// Tab Bạn bè — danh sách bạn và số dư nhanh.
class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  static const double phoneWidth = 390;

  static const Color _indigo = Color(0xFF4F46E5);
  static const Color _text = Color(0xFF191C1D);
  static const Color _muted = Color(0xFF464555);
  static const Color _label = Color(0xFF777587);
  static const Color _red = Color(0xFFBA1A1A);
  static const Color _dotOnline = Color(0xFF6BFF8F);

  static String _friendActivityLabel(int updatedAtMs) {
    final t = DateTime.fromMillisecondsSinceEpoch(updatedAtMs);
    final diff = DateTime.now().difference(t);
    if (diff.inSeconds < 60) return 'Vừa cập nhật';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return '${diff.inHours} giờ trước';
    if (diff.inDays < 7) return '${diff.inDays} ngày trước';
    return '${t.day}/${t.month}/${t.year}';
  }

  static String _friendContactLine(FriendEntity f) {
    final p = f.phone?.trim();
    if (p != null && p.isNotEmpty && !p.startsWith('peer:')) return p;
    final e = f.email?.trim();
    if (e != null && e.isNotEmpty) return e;
    if (f.peerPublicId != null && f.peerPublicId!.isNotEmpty) {
      return 'Dùng app Chia tiền (QR)';
    }
    final legacyPeer = f.phone?.trim();
    if (legacyPeer != null && legacyPeer.startsWith('peer:')) {
      return 'Dùng app Chia tiền (QR)';
    }
    return 'Chưa có SĐT / email';
  }

  static String _friendTag(FriendEntity f) {
    if (f.peerPublicId != null && f.peerPublicId!.isNotEmpty) {
      return 'KẾT BẠN QR';
    }
    final p = f.phone?.trim();
    if (p != null && p.startsWith('peer:')) return 'KẾT BẠN QR';
    return 'DANH BẠ';
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTokens.of(context);
    return ClayTabScaffold(
      phoneWidth: phoneWidth,
      activeIndex: 1,
      onNavTap: (i) {
        if (i == 0) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const GroupListScreen(),
            ),
          );
        } else if (i == 2) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const ActivityScreen(),
            ),
          );
        } else if (i == 3) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const SettingsScreen(),
            ),
          );
        }
      },
      floatingAction: _fabAdd(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClayHeader(
            title: 'Bạn bè',
            actions: [
              ClayIconButton(
                icon: Icons.qr_code_2_outlined,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const FriendQrShowScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                24,
                8,
                24,
                AppBottomNav.navHeight + 88,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _searchField(context),
                  const SizedBox(height: 16),
                  _inviteCard(context),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Danh sách bạn bè',
                        style: TextStyle(
                          color: clay.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.5,
                        ),
                      ),
                      Text(
                        'Theo hoạt động',
                        style: TextStyle(
                          color: clay.textMuted,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                              const SizedBox(height: 24),
                              StreamBuilder<List<FriendEntity>>(
                                stream: context
                                    .read<FriendRepository>()
                                    .watchAll(),
                                builder: (context, snap) {
                                  if (snap.connectionState ==
                                          ConnectionState.waiting &&
                                      !snap.hasData) {
                                    return const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 40),
                                      child: Center(
                                        child: SizedBox(
                                          width: 28,
                                          height: 28,
                                          child: CircularProgressIndicator(
                                            color: _indigo,
                                            strokeWidth: 2.5,
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                  if (snap.hasError) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 24),
                                      child: Text(
                                        'Không tải được danh bạ: ${snap.error}',
                                        style: const TextStyle(
                                          color: _red,
                                          fontSize: 14,
                                        ),
                                      ),
                                    );
                                  }
                                  final friends = snap.data ?? [];
                                  if (friends.isEmpty) {
                                    return const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 32),
                                      child: Text(
                                        'Chưa có bạn trong danh bạ.\nNhấn + để thêm thủ công hoặc kết bạn QR.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: _muted,
                                          fontSize: 15,
                                          height: 1.5,
                                        ),
                                      ),
                                    );
                                  }
                                  return Column(
                                    children: [
                                      for (var i = 0; i < friends.length; i++) ...[
                                        if (i > 0) const SizedBox(height: 12),
                                        _dismissibleFriendTile(
                                          context,
                                          friends[i],
                                        ),
                                      ],
                                    ],
                                  );
                                },
                              ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchField(BuildContext context) {
    final clay = ClayTokens.of(context);
    return ClaySurface(
      variant: ClayVariant.recessed,
      color: clay.surfaceRecessed,
      borderRadius: BorderRadius.circular(16),
      onTap: () {},
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Icon(Icons.search, color: clay.textMuted, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Tìm kiếm bạn bè...',
              style: TextStyle(
                color: clay.textMuted,
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inviteCard(BuildContext context) {
    return StreamBuilder<int>(
      stream: context.read<FriendInviteRepository>().watchIncomingOpenCount(),
      builder: (context, snap) {
        final n = snap.data ?? 0;
        final subtitle = n == 0
            ? 'Chưa có lời mời — cần quét mã chia://invite từ người gửi'
            : (n == 1
                ? 'Bạn có 1 lời mời mới'
                : 'Bạn có $n lời mời mới');
        final clay = ClayTokens.of(context);
        return ClaySurface(
          borderRadius: BorderRadius.circular(16),
          color: clay.activeTabBg.withValues(alpha: 0.55),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const FriendIncomingInvitesScreen(),
              ),
            );
          },
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ClaySurface(
                width: 40,
                height: 40,
                borderRadius: BorderRadius.circular(20),
                gradient: clay.primaryGradient,
                variant: ClayVariant.flat,
                child: const Icon(
                  Icons.person_add_alt_1,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lời mời kết bạn',
                      style: TextStyle(
                        color: clay.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.43,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: n > 0 ? clay.textPrimary : clay.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        height: 1.33,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: clay.primary),
            ],
          ),
        );
      },
    );
  }

  Widget _dismissibleFriendTile(BuildContext context, FriendEntity friend) {
    return Dismissible(
      key: ValueKey<String>('friend_tile_${friend.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Xóa khỏi danh bạ?'),
            content: Text(
              'Bạn có chắc muốn xóa "${friend.displayName}" khỏi danh sách bạn bè?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Huỷ'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _red),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Xóa'),
              ),
            ],
          ),
        );
        if (ok != true || !context.mounted) return false;
        try {
          await context.read<FriendRepository>().delete(friend.id);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Đã xóa ${friend.displayName}.'),
              ),
            );
          }
          return true;
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Không xóa được: $e'),
                backgroundColor: _red,
              ),
            );
          }
          return false;
        }
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: _red,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
      ),
      child: _friendTile(
        name: friend.displayName,
        activity: _friendActivityLabel(friend.updatedAt),
        online: false,
        primaryLine: _friendContactLine(friend),
        primaryColor: _label,
        tag: _friendTag(friend),
      ),
    );
  }

  Widget _friendTile({
    required String name,
    required String activity,
    required bool online,
    required String primaryLine,
    required Color primaryColor,
    required String tag,
  }) {
    return Builder(
      builder: (context) {
        final clay = ClayTokens.of(context);
        return ClaySurface(
          padding: const EdgeInsets.all(16),
          borderRadius: BorderRadius.circular(18),
          child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: online ? _dotOnline : _label,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFF3F4F5),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: clay.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                  ),
                ),
                Text(
                  activity,
                  style: TextStyle(
                    color: clay.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                primaryLine,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1.43,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                tag,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: clay.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ],
          ),
        );
      },
    );
  }

  void _showAddFriendOptions(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Thêm bạn',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _text,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.edit_outlined, color: _indigo),
                  title: const Text(
                    'Thêm thủ công',
                    style: TextStyle(
                      color: _text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(
                    'Nhập tên, SĐT hoặc email',
                    style: TextStyle(color: _muted, fontSize: 13),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AddFriendScreen(),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.qr_code_2_outlined, color: _indigo),
                  title: const Text(
                    'Mã QR của tôi',
                    style: TextStyle(
                      color: _text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(
                    'Cho bạn bè quét hoặc sao chép UUID',
                    style: TextStyle(color: _muted, fontSize: 13),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const FriendQrShowScreen(),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.qr_code_scanner_outlined, color: _indigo),
                  title: const Text(
                    'Quét QR bạn bè',
                    style: TextStyle(
                      color: _text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(
                    'Camera trong app → nhập tên → lưu',
                    style: TextStyle(color: _muted, fontSize: 13),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const FriendQrScanScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _fabAdd(BuildContext context) {
    final clay = ClayTokens.of(context);
    return ClaySurface(
      width: 56,
      height: 56,
      borderRadius: BorderRadius.circular(18),
      gradient: clay.primaryGradient,
      onTap: () => _showAddFriendOptions(context),
      child: const Icon(Icons.add, color: Colors.white, size: 28),
    );
  }
}
