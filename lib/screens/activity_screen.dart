import 'package:chia_tien/theme/clay_tokens.dart';
import 'package:chia_tien/widgets/clay/clay_header.dart';
import 'package:chia_tien/widgets/clay/clay_surface.dart';
import 'package:chia_tien/widgets/clay/clay_tab_scaffold.dart';
import 'package:flutter/material.dart';

import '../widgets/app_bottom_nav.dart';
import 'friends_screen.dart';
import 'group_list_screen.dart';
import 'settings_screen.dart';

/// Màn Hoạt động — Lời mời / Thông báo.
class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  static const double phoneWidth = 390;

  static const Color _purple = Color(0xFF3525CD);
  static const Color _indigo = Color(0xFF4F46E5);
  static const Color _text = Color(0xFF191C1D);
  static const Color _muted = Color(0xFF777587);
  static const Color _subtle = Color(0xFF464555);

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  int _segment = 0;

  @override
  Widget build(BuildContext context) {
    const invites = <_InvitationItem>[];

    return ClayTabScaffold(
      phoneWidth: ActivityScreen.phoneWidth,
      activeIndex: 2,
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
        } else if (i == 3) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const SettingsScreen(),
            ),
          );
        }
      },
      floatingAction: _filterFab(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ClayHeader(title: 'Hoạt động', centerTitle: false),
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
                  _segmentedControl(context),
                  const SizedBox(height: 24),
                  if (_segment == 0)
                    _buildInvitationsBody(invites)
                  else
                    const _NotificationsBody(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _segmentedControl(BuildContext context) {
    final clay = ClayTokens.of(context);
    return ClaySurface(
      variant: ClayVariant.recessed,
      color: clay.surfaceRecessed,
      borderRadius: BorderRadius.circular(999),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: _SegmentChip(
              label: 'Lời mời',
              selected: _segment == 0,
              onTap: () => setState(() => _segment = 0),
            ),
          ),
          Expanded(
            child: _SegmentChip(
              label: 'Thông báo',
              selected: _segment == 1,
              onTap: () => setState(() => _segment = 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvitationsBody(List<_InvitationItem> invites) {
    if (invites.isEmpty) {
      return const _InvitationsEmpty();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionLabel('HÔM NAY'),
        const SizedBox(height: 16),
        _InvitationCard(item: invites[0]),
        if (invites.length > 1) ...[
          const SizedBox(height: 16),
          _sectionLabel('HÔM QUA'),
          const SizedBox(height: 16),
          _InvitationCard(item: invites[1]),
        ],
      ],
    );
  }

  Widget _filterFab(BuildContext context) {
    final clay = ClayTokens.of(context);
    return ClaySurface(
      width: 56,
      height: 56,
      borderRadius: BorderRadius.circular(18),
      gradient: clay.primaryGradient,
      onTap: () {},
      child: const Icon(Icons.filter_list, color: Colors.white, size: 26),
    );
  }

  static Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0x99464555),
        fontSize: 12,
        fontWeight: FontWeight.w700,
        height: 1.33,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _SegmentChip extends StatelessWidget {
  const _SegmentChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final clay = ClayTokens.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? clay.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: clay.shadowOuter.withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? clay.primary : clay.textSecondary,
              fontSize: 14,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              height: 1.43,
            ),
          ),
        ),
      ),
    );
  }
}

class _InvitationItem {
  const _InvitationItem({
    required this.title,
    required this.inviterName,
    required this.timeLabel,
    required this.message,
    required this.avatarInitials,
  });

  final String title;
  final String inviterName;
  final String timeLabel;
  final String message;
  final String avatarInitials;
}

class _InvitationCard extends StatelessWidget {
  const _InvitationCard({required this.item});

  final _InvitationItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 20,
            offset: Offset(0, 4),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _squareAvatar(item.avatarInitials),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        color: ActivityScreen._text,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                        ),
                        children: [
                          const TextSpan(
                            text: 'invited by ',
                            style: TextStyle(
                              color: ActivityScreen._subtle,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          TextSpan(
                            text: item.inviterName,
                            style: const TextStyle(
                              color: ActivityScreen._purple,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                item.timeLabel,
                style: const TextStyle(
                  color: ActivityScreen._muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '"${item.message}"',
            style: const TextStyle(
              color: ActivityScreen._subtle,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {},
                    borderRadius: BorderRadius.circular(12),
                    child: Ink(
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment(0.16, -0.48),
                          end: Alignment(0.84, 1.48),
                          colors: [ActivityScreen._purple, ActivityScreen._indigo],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x333525CD),
                            blurRadius: 16,
                            offset: Offset(0, 8),
                            spreadRadius: -4,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'Chấp nhận',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Material(
                  color: const Color(0xFFE7E8E9),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () {},
                    borderRadius: BorderRadius.circular(12),
                    child: const SizedBox(
                      height: 48,
                      child: Center(
                        child: Text(
                          'Từ chối',
                          style: TextStyle(
                            color: ActivityScreen._subtle,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _squareAvatar(String initials) {
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E3E4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEEEF), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFEDEEEF),
            spreadRadius: 2,
          ),
        ],
      ),
      child: Text(
        initials,
        style: const TextStyle(
          color: Color(0xFF464555),
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _InvitationsEmpty extends StatelessWidget {
  const _InvitationsEmpty();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 24),
        const Text(
          'Không có lời mời nào',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: ActivityScreen._text,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            height: 1.33,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Các lời mời tham gia nhóm mới của bạn sẽ\nxuất hiện tại đây.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: ActivityScreen._subtle,
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.63,
          ),
        ),
        const SizedBox(height: 40),
        SizedBox(
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: const Color(0x0C3525CD),
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1E4D44E3),
                      blurRadius: 32,
                      offset: Offset(0, 12),
                      spreadRadius: -8,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.mail_outline,
                  size: 72,
                  color: ActivityScreen._purple,
                ),
              ),
              Positioned(
                right: 24,
                bottom: 32,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0x19C7C4D8)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x19000000),
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        Icons.mark_email_read_outlined,
                        color: Color(0xFF006E2F),
                        size: 28,
                      ),
                      Positioned(
                        right: -2,
                        top: -2,
                        child: CircleAvatar(
                          radius: 5,
                          backgroundColor: Color(0xFF6BFF8F),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: const Color(0x4CC7C4D8),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: const Color(0x4CC7C4D8),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              width: 32,
              height: 8,
              decoration: BoxDecoration(
                color: const Color(0x333525CD),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => const GroupListScreen(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: Ink(
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [ActivityScreen._purple, ActivityScreen._indigo],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x3F4D44E3),
                      blurRadius: 32,
                      offset: Offset(0, 12),
                      spreadRadius: -8,
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    'Khám phá các nhóm',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NotificationsBody extends StatelessWidget {
  const _NotificationsBody();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 24),
      child: Column(
        children: [
          Text(
            'Chưa có thông báo',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ActivityScreen._text,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.33,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Hoạt động nhóm và thanh toán sẽ hiển thị tại đây\nkhi có dữ liệu thật từ tài khoản của bạn.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ActivityScreen._subtle,
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
