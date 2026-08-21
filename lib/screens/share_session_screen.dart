import 'package:chia_tien/presentation/providers/share_session_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Máy A — bật HTTP server tạm + hiển thị QR cho thành viên xem (read-only).
class ShareSessionScreen extends StatelessWidget {
  const ShareSessionScreen({super.key, required this.groupId, this.groupTitle});

  final String groupId;
  final String? groupTitle;

  static const Color _purple = Color(0xFF3525CD);
  static const Color _bg = Color(0xFFF8F9FA);

  @override
  Widget build(BuildContext context) {
    final share = context.watch<ShareSessionProvider>();

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        title: const Text('Chia sẻ xem nhóm'),
        leading: IconButton(
          icon: const Icon(Icons.close, color: _purple),
          onPressed: () async {
            await share.stopShare();
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (groupTitle != null) ...[
              Text(
                groupTitle!,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
            ],
            const Text(
              'Thành viên quét QR để xem số liệu tại thời điểm này. '
              'Họ không thể sửa — chỉ xem.',
              style: TextStyle(color: Color(0xFF464555), height: 1.4),
            ),
            const SizedBox(height: 24),
            if (!share.isActive) ...[
              FilledButton(
                onPressed: share.phase == ShareSessionPhase.starting
                    ? null
                    : () => share.startShare(groupId: groupId),
                style: FilledButton.styleFrom(backgroundColor: _purple),
                child: Text(
                  share.phase == ShareSessionPhase.starting
                      ? 'Đang bật…'
                      : 'Bật chia sẻ',
                ),
              ),
            ] else ...[
              Center(
                child: share.qrPayload == null
                    ? const CircularProgressIndicator(color: _purple)
                    : QrImageView(
                        data: share.qrPayload!,
                        size: 220,
                        backgroundColor: Colors.white,
                      ),
              ),
              const SizedBox(height: 16),
              if (share.hostIp != null && share.port != null)
                Text(
                  'http://${share.hostIp}:${share.port}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontFamily: 'monospace'),
                ),
              if (share.expiresAt != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Phiên đến: ${share.expiresAt!.toLocal()}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF777587)),
                  ),
                ),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () => share.stopShare(),
                child: const Text('Dừng chia sẻ'),
              ),
            ],
            if (share.lastError != null) ...[
              const SizedBox(height: 16),
              Text(
                share.lastError!,
                style: const TextStyle(color: Color(0xFFBA1A1A)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
