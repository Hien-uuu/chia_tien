import 'package:chia_tien/core/crypto/profile_card_codec.dart';
import 'package:chia_tien/core/device/device_identity.dart';
import 'package:chia_tien/data/datasources/local/hive_local_storage.dart';
import 'package:chia_tien/domain/entities/friend_entity.dart';
import 'package:chia_tien/domain/repositories/profile_repository.dart';
import 'package:chia_tien/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'edit_profile_screen.dart';
import 'friend_qr_scan_screen.dart';

/// Hiển thị QR thông tin cá nhân (mã hóa) — cần điền hồ sơ trước.
class FriendQrShowScreen extends StatefulWidget {
  const FriendQrShowScreen({super.key});

  static const double phoneWidth = 390;

  @override
  State<FriendQrShowScreen> createState() => _FriendQrShowScreenState();
}

class _FriendQrShowScreenState extends State<FriendQrShowScreen> {
  LocalProfileEntity? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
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
      MaterialPageRoute<bool>(builder: (_) => const EditProfileScreen()),
    );
    if (ok == true) await _reload();
  }

  Future<String?> _buildQrPayload() async {
    final profile = _profile;
    if (profile == null || !profile.isComplete) return null;
    final storage = context.read<HiveLocalStorage>();
    final deviceId = await DeviceIdentity.getOrCreatePublicId(storage);
    final enc = ProfileCardCodec.encode(
      ProfileCardPayload(
        displayName: profile.displayName.trim(),
        devicePublicId: deviceId,
        phone: profile.phone,
        email: profile.email,
        qrNoteUri: profile.qrNoteUri,
      ),
    );
    return DeviceIdentity.profileCardQrPayload(enc);
  }

  @override
  Widget build(BuildContext context) {
    final complete = _profile?.isComplete ?? false;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: FriendQrShowScreen.phoneWidth,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back, color: AppColors.purple),
                      ),
                      const Expanded(
                        child: Text(
                          'Mã QR của tôi',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.purple,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Quét QR bạn bè',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const FriendQrScanScreen(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.qr_code_scanner_outlined,
                          color: AppColors.purple,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _loading
                      ? const Center(
                          child: CircularProgressIndicator(color: AppColors.purple),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (!complete) ...[
                                const Text(
                                  'Điền thông tin cá nhân để tạo mã QR chia sẻ. '
                                  'Người dùng app quét mã sẽ thêm bạn nhanh; '
                                  'người không dùng app vẫn nhập tay.',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 14,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                FilledButton.icon(
                                  onPressed: _openEditProfile,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.purple,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                  ),
                                  icon: const Icon(Icons.person_outline),
                                  label: const Text('Điền thông tin cá nhân'),
                                ),
                              ] else ...[
                                Text(
                                  'Đưa màn hình này cho người kia quét. '
                                  'Mã chứa tên, liên hệ và mã thiết bị (đã mã hóa chung app).',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 14,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _profile!.displayName,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                FutureBuilder<String?>(
                                  future: _buildQrPayload(),
                                  builder: (context, snap) {
                                    if (!snap.hasData) {
                                      return const Center(
                                        child: Padding(
                                          padding: EdgeInsets.all(24),
                                          child: CircularProgressIndicator(
                                            color: AppColors.purple,
                                          ),
                                        ),
                                      );
                                    }
                                    final qrData = snap.data!;
                                    return Container(
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        color: AppColors.surface,
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0x0C000000),
                                            blurRadius: 12,
                                            offset: Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        children: [
                                          Center(
                                            child: QrImageView(
                                              data: qrData,
                                              version: QrVersions.auto,
                                              size: 220,
                                              eyeStyle: const QrEyeStyle(
                                                eyeShape: QrEyeShape.square,
                                                color: AppColors.textPrimary,
                                              ),
                                              dataModuleStyle: const QrDataModuleStyle(
                                                dataModuleShape: QrDataModuleShape.square,
                                                color: AppColors.purple,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          TextButton.icon(
                                            onPressed: () {
                                              Clipboard.setData(
                                                ClipboardData(text: qrData),
                                              );
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                  content: Text('Đã sao chép mã QR'),
                                                ),
                                              );
                                            },
                                            icon: const Icon(
                                              Icons.copy_outlined,
                                              color: AppColors.purple,
                                              size: 20,
                                            ),
                                            label: const Text(
                                              'Sao chép mã',
                                              style: TextStyle(
                                                color: AppColors.purple,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: _openEditProfile,
                                            child: const Text('Sửa thông tin cá nhân'),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                              const SizedBox(height: 28),
                              OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const FriendQrScanScreen(),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.qr_code_scanner_outlined),
                                label: const Text('Quét QR của bạn bè để thêm'),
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
