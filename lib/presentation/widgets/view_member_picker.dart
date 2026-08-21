import 'package:chia_tien/data/share/share_bundle.dart';
import 'package:chia_tien/domain/entities/group_entity.dart';
import 'package:flutter/material.dart';

/// Chọn tên thành viên để hiển thị số nợ net trên bản xem.
Future<String?> showViewMemberPicker(
  BuildContext context, {
  required ShareBundle bundle,
}) async {
  final members = bundle.members
      .map(GroupMemberEntity.fromMap)
      .where((m) => m.leftAt == null)
      .toList();
  if (members.isEmpty) return null;
  if (members.length == 1) return members.first.id;

  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: const Color(0xFFF8F9FA),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Bạn là ai trong nhóm?',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF191C1D),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Chọn tên để xem phần nợ / cho mượn của bạn trên bản snapshot.',
                style: TextStyle(color: Color(0xFF464555), fontSize: 13),
              ),
              const SizedBox(height: 16),
              ...members.map(
                (m) => ListTile(
                  title: Text(m.displayName),
                  subtitle: m.role == 'owner' ? const Text('Trưởng nhóm') : null,
                  onTap: () => Navigator.of(ctx).pop(m.id),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
