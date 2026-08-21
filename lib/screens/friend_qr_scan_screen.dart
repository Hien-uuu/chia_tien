import 'package:chia_tien/core/crypto/profile_card_codec.dart';
import 'package:chia_tien/core/device/device_identity.dart';
import 'package:chia_tien/data/datasources/local/hive_local_storage.dart';
import 'package:chia_tien/data/datasources/remote/share_remote_client.dart';
import 'package:chia_tien/data/share/share_uri.dart';
import 'package:chia_tien/domain/repositories/friend_invite_repository.dart';
import 'package:chia_tien/domain/repositories/friend_repository.dart';
import 'package:chia_tien/domain/repositories/share_view_repository.dart';
import 'package:chia_tien/presentation/widgets/view_member_picker.dart';
import 'package:chia_tien/theme/app_colors.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import 'friend_invite_ack_qr_screen.dart';
import 'friend_send_invite_screen.dart';
import 'group_detail_screen.dart';

/// Mục đích quét — tách tab Nhóm (xem nhóm) và tab Bạn bè (bạn bè / lời mời).
enum QrScanPurpose {
  /// `chia://view` — nhận snapshot nhóm.
  viewGroup,

  /// `chia://profile` | invite | pair — không xử lý mã xem nhóm.
  friends,
}

/// Quét QR theo [purpose].
class FriendQrScanScreen extends StatefulWidget {
  const FriendQrScanScreen({super.key, this.purpose = QrScanPurpose.friends});

  final QrScanPurpose purpose;

  static const double phoneWidth = 390;

  @override
  State<FriendQrScanScreen> createState() => _FriendQrScanScreenState();
}

class _FriendQrScanScreenState extends State<FriendQrScanScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );

  bool _handled = false;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleRaw(String raw) async {
    if (_handled || _busy || !mounted) return;
    final t = raw.trim();
    if (t.isEmpty) return;

    final storage = context.read<HiveLocalStorage>();
    final inviteRepo = context.read<FriendInviteRepository>();
    final myId = DeviceIdentity.normPeerId(
      await DeviceIdentity.getOrCreatePublicId(storage),
    );

    final viewUri = ShareViewUri.parse(t);
    if (viewUri != null && widget.purpose != QrScanPurpose.viewGroup) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mã xem nhóm — quét ở tab Nhóm (Nhóm đang xem → +).'),
          ),
        );
      }
      return;
    }
    if (viewUri != null) {
      setState(() {
        _handled = true;
        _busy = true;
      });
      _controller.stop();
      try {
        final shareView = context.read<ShareViewRepository>();
        final session = await shareView.receiveFromHost(viewUri);
        if (!mounted) return;
        final bundle = await shareView.loadBundle(session.snapshotId);
        if (!mounted) return;
        if (bundle == null) {
          throw ShareRemoteException('Không đọc được snapshot đã tải.');
        }
        final nav = Navigator.of(context);
        final messenger = ScaffoldMessenger.of(context);
        final memberId = await showViewMemberPicker(context, bundle: bundle);
        if (!mounted) return;
        if (memberId == null) {
          await shareView.removeSession(session.snapshotId);
          setState(() {
            _handled = false;
            _busy = false;
          });
          _controller.start();
          messenger.showSnackBar(
            const SnackBar(content: Text('Cần chọn tên trong nhóm để xem số liệu.')),
          );
          return;
        }
        await shareView.setViewerMember(session.snapshotId, memberId);
        if (!mounted) return;
        setState(() => _busy = false);
        await nav.pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => GroupDetailScreen(
              groupId: session.groupId,
              snapshotId: session.snapshotId,
              readOnly: true,
            ),
          ),
        );
      } catch (e) {
        if (mounted) {
          setState(() {
            _handled = false;
            _busy = false;
          });
          _controller.start();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        }
      }
      return;
    }

    if (widget.purpose == QrScanPurpose.viewGroup) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mã không hợp lệ. Cần QR chia://view từ chủ nhóm.'),
          ),
        );
      }
      return;
    }

    final profileEnc = DeviceIdentity.parseProfileCardEncrypted(t);
    if (profileEnc != null) {
      setState(() {
        _handled = true;
        _busy = true;
      });
      _controller.stop();
      try {
        final card = ProfileCardCodec.decode(profileEnc);
        if (card == null) {
          throw StateError('Không giải mã được thẻ thông tin.');
        }
        final peer = DeviceIdentity.normPeerId(card.devicePublicId);
        if (peer == myId) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Đây là mã QR của chính bạn.')),
            );
            setState(() {
              _handled = false;
              _busy = false;
            });
            _controller.start();
          }
          return;
        }
        if (!mounted) return;
        setState(() => _busy = false);
        final friends = context.read<FriendRepository>();
        final existing = await friends.findByPeerPublicId(peer);
        if (!mounted) return;
        if (existing != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${existing.displayName} đã có trong danh bạ.')),
          );
          Navigator.of(context).pop();
          return;
        }
        final action = await showDialog<String>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(card.displayName),
            content: Text(
              'Thêm ${card.displayName} vào danh bạ?\n'
              'Người này dùng app — bạn có thể mời nhóm / gửi lời mời sau.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, 'cancel'),
                child: const Text('Huỷ'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, 'add'),
                child: const Text('Thêm'),
              ),
            ],
          ),
        );
        if (!mounted) return;
        if (action == 'add') {
          setState(() => _busy = true);
          await friends.create(
            displayName: card.displayName,
            phone: card.phone,
            email: card.email,
            peerPublicId: peer,
            qrNoteUri: card.qrNoteUri,
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Đã thêm ${card.displayName}.')),
            );
            Navigator.of(context).pop();
          }
        } else {
          setState(() {
            _handled = false;
            _busy = false;
          });
          _controller.start();
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _handled = false;
            _busy = false;
          });
          _controller.start();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        }
      }
      return;
    }

    final ack = DeviceIdentity.parseInviteAckUri(t);
    if (ack != null) {
      if (ack.inviterPeerPublicId != myId) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Mã hoàn tất không dành cho thiết bị này.'),
            ),
          );
        }
        return;
      }
      setState(() {
        _handled = true;
        _busy = true;
      });
      _controller.stop();
      try {
        await inviteRepo.applyInviteAck(ack);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã thêm bạn vào danh bạ.')),
        );
        Navigator.of(context).pop();
      } catch (e) {
        if (mounted) {
          setState(() {
            _handled = false;
            _busy = false;
          });
          _controller.start();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        }
      }
      return;
    }

    final inv = DeviceIdentity.parseInviteUri(t);
    if (inv != null) {
      if (inv.toPeerPublicId != myId) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Lời mời này dành cho thiết bị khác.'),
            ),
          );
        }
        return;
      }
      setState(() {
        _handled = true;
        _busy = true;
      });
      _controller.stop();
      try {
        await inviteRepo.ensureIncomingFromScan(inv);
        if (!mounted) return;
        setState(() => _busy = false);
        final action = await showDialog<String>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: Text('Lời mời từ ${inv.fromDisplayName}'),
            content: const Text(
              'Chấp nhận để thêm người này vào danh bạ và hiển thị mã hoàn tất cho họ quét.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, 'decline'),
                child: const Text('Từ chối'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, 'accept'),
                child: const Text('Chấp nhận'),
              ),
            ],
          ),
        );
        if (!mounted) return;
        if (action == 'accept') {
          setState(() => _busy = true);
          final ackUri = await inviteRepo.acceptInvite(inv.inviteId);
          if (!mounted) return;
          setState(() => _busy = false);
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => FriendInviteAckQrScreen(ackQrPayload: ackUri),
            ),
          );
          if (mounted) Navigator.of(context).pop();
        } else if (action == 'decline') {
          await inviteRepo.declineInvite(inv.inviteId);
          if (mounted) Navigator.of(context).pop();
        } else {
          setState(() {
            _handled = false;
          });
          _controller.start();
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _handled = false;
            _busy = false;
          });
          _controller.start();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        }
      }
      return;
    }

    final peer = DeviceIdentity.parsePublicIdOrUuid(t);
    if (peer != null) {
      final p = DeviceIdentity.normPeerId(peer);
      if (p == myId) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đây là mã của chính bạn.')),
          );
        }
        return;
      }
      setState(() => _handled = true);
      _controller.stop();
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => FriendSendInviteScreen(toPeerPublicId: p),
        ),
      );
      return;
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không đọc được mã. Thử link chia://invite hoặc chia://pair.'),
        ),
      );
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled || _busy) return;
    for (final b in capture.barcodes) {
      final raw = b.rawValue;
      if (raw == null || raw.isEmpty) continue;
      _handleRaw(raw);
      return;
    }
  }

  Future<void> _showManualEntry() async {
    final ctrl = TextEditingController();
    bool? ok;
    String pasted = '';
    try {
      ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Dán link hoặc UUID'),
          content: TextField(
            controller: ctrl,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText:
                  'chia://profile?...\nchia://view?...\nchia://invite?...\nchia://invite-ack?...\nchia://pair?d=...\nhoặc UUID',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Huỷ'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Dùng'),
            ),
          ],
        ),
      );
      pasted = ctrl.text;
    } finally {
      ctrl.dispose();
    }
    if (ok != true || !mounted) return;
    await _handleRaw(pasted);
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Quét QR'),
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.purple,
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Quét QR chỉ hỗ trợ trên Android và iOS.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          widget.purpose == QrScanPurpose.viewGroup
              ? 'Quét QR xem nhóm'
              : 'Quét QR bạn bè',
        ),
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Nhập tay',
            onPressed: _busy ? null : _showManualEntry,
            icon: const Icon(Icons.keyboard_alt_outlined),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          if (_busy)
            const ColoredBox(
              color: Colors.black26,
              child: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 32,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                widget.purpose == QrScanPurpose.viewGroup
                    ? 'Quét mã chia://view từ chủ nhóm để thêm bản xem read-only.'
                    : 'Quét mã thông tin cá nhân (chia://profile), mã bạn bè '
                        '(chia://pair / invite) hoặc mã hoàn tất (chia://invite-ack).',
                style: const TextStyle(color: Colors.white, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
