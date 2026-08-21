import 'package:chia_tien/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Mã `chia://invite-ack` — người gửi lời mời ban đầu quét để thêm người kia.
class FriendInviteAckQrScreen extends StatelessWidget {
  const FriendInviteAckQrScreen({
    super.key,
    required this.ackQrPayload,
  });

  final String ackQrPayload;

  static const double phoneWidth = 390;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Hoàn tất kết bạn'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.purple,
      ),
      body: Center(
        child: SizedBox(
          width: phoneWidth,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Cho người đã gửi lời mời quét mã này để họ thêm bạn vào danh bạ.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: QrImageView(
                    data: ackQrPayload,
                    version: QrVersions.auto,
                    size: 240,
                    backgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.purple,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Xong'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
