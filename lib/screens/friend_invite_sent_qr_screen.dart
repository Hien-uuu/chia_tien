import 'package:chia_tien/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Màn hiển thị QR `chia://invite` — máy nhận lời mời phải quét mã này.
class FriendInviteSentQrScreen extends StatelessWidget {
  const FriendInviteSentQrScreen({
    super.key,
    required this.inviteQrPayload,
  });

  final String inviteQrPayload;

  static const double phoneWidth = 390;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mã lời mời'),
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
                  'Đưa màn hình này cho người bạn muốn kết bạn. '
                  'Họ mở app → Quét QR → quét mã bên dưới để nhận lời mời.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: QrImageView(
                    data: inviteQrPayload,
                    version: QrVersions.auto,
                    size: 240,
                    backgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                SelectableText(
                  inviteQrPayload,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Sau khi họ chấp nhận, họ sẽ cho bạn quét mã hoàn tất để thêm họ vào danh bạ của bạn.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.45,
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
