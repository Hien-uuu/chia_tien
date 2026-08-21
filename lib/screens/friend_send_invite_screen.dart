import 'package:chia_tien/core/device/device_identity.dart';
import 'package:chia_tien/data/datasources/local/hive_local_storage.dart';
import 'package:chia_tien/domain/repositories/friend_invite_repository.dart';
import 'package:chia_tien/domain/repositories/profile_repository.dart';
import 'package:chia_tien/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'friend_invite_sent_qr_screen.dart';

/// Sau khi quét QR định danh (`chia://pair`) của người kia — gửi lời mời và hiển thị mã [chia://invite].
class FriendSendInviteScreen extends StatefulWidget {
  const FriendSendInviteScreen({
    super.key,
    required this.toPeerPublicId,
  });

  final String toPeerPublicId;

  static const double phoneWidth = 390;

  @override
  State<FriendSendInviteScreen> createState() => _FriendSendInviteScreenState();
}

class _FriendSendInviteScreenState extends State<FriendSendInviteScreen> {
  final _nameController = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadName());
  }

  Future<void> _loadName() async {
    final profile = await context.read<ProfileRepository>().getLocalProfile();
    if (profile == null) return;
    final n = profile.displayName.trim();
    if (n.isNotEmpty && mounted) _nameController.text = n;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nhập tên hiển thị khi gửi lời mời.')),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      final uri = await context.read<FriendInviteRepository>().createOutgoingInvite(
            toPeerPublicId: DeviceIdentity.normPeerId(widget.toPeerPublicId),
            fromDisplayName: name,
          );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => FriendInviteSentQrScreen(inviteQrPayload: uri),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final short = DeviceIdentity.shortDisplayCode(
      DeviceIdentity.normPeerId(widget.toPeerPublicId),
    );
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Gửi lời mời'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.purple,
      ),
      body: Center(
        child: SizedBox(
          width: FriendSendInviteScreen.phoneWidth,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Bạn sẽ gửi lời mời kết bạn tới người có mã $short.\n'
                  'Họ cần quét mã QR lời mời ở bước sau (hai máy đứng cạnh nhau).',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Tên hiển thị của bạn',
                    hintText: 'Ví dụ: Minh',
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _busy ? null : _send,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppColors.purple,
                  ),
                  child: _busy
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Tạo mã lời mời'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
