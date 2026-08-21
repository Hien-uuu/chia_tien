import 'package:chia_tien/core/device/device_identity.dart';
import 'package:chia_tien/domain/entities/friend_entity.dart';
import 'package:chia_tien/domain/repositories/friend_invite_repository.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'friend_invite_ack_qr_screen.dart';

/// Danh sách lời mời đến (chưa xử lý) — mở từ thẻ "Lời mời kết bạn".
class FriendIncomingInvitesScreen extends StatelessWidget {
  const FriendIncomingInvitesScreen({super.key});

  static const double phoneWidth = 390;
  static const Color _indigo = Color(0xFF4F46E5);
  static const Color _purple = Color(0xFF3525CD);
  static const Color _text = Color(0xFF191C1D);
  static const Color _muted = Color(0xFF464555);
  static const Color _red = Color(0xFFBA1A1A);

  @override
  Widget build(BuildContext context) {
    final repo = context.read<FriendInviteRepository>();
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Lời mời kết bạn'),
        backgroundColor: const Color(0xFFF8F9FA),
        foregroundColor: _purple,
      ),
      body: Center(
        child: SizedBox(
          width: phoneWidth,
          child: StreamBuilder<List<FriendInviteEntity>>(
            stream: repo.watchIncomingOpen(),
            builder: (context, snap) {
              if (snap.hasError) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Lỗi: ${snap.error}',
                    style: const TextStyle(color: _red),
                  ),
                );
              }
              final list = snap.data ?? [];
              if (list.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Chưa có lời mời.\n'
                    'Khi ai đó gửi lời mời, họ cần cho bạn quét mã QR lời mời (chia://invite). '
                    'Lời mời chỉ đến khi bạn quét mã QR của người gửi.',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final inv = list[i];
                  final code = DeviceIdentity.shortDisplayCode(inv.fromPeerPublicId);
                  return Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            inv.fromDisplayName,
                            style: const TextStyle(
                              color: _text,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Mã thiết bị: $code',
                            style: const TextStyle(
                              color: _muted,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () async {
                                    try {
                                      await repo.declineInvite(inv.id);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Đã từ chối.'),
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('$e')),
                                        );
                                      }
                                    }
                                  },
                                  child: const Text('Từ chối'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: _indigo,
                                  ),
                                  onPressed: () async {
                                    try {
                                      final ack = await repo.acceptInvite(inv.id);
                                      if (!context.mounted) return;
                                      await Navigator.of(context).push<void>(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              FriendInviteAckQrScreen(ackQrPayload: ack),
                                        ),
                                      );
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('$e')),
                                        );
                                      }
                                    }
                                  },
                                  child: const Text('Chấp nhận'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
