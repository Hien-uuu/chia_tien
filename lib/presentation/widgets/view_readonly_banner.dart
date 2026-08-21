import 'package:chia_tien/domain/entities/view_session.dart';
import 'package:flutter/material.dart';

class ViewReadonlyBanner extends StatelessWidget {
  const ViewReadonlyBanner({super.key, required this.session});

  final ViewSession session;

  @override
  Widget build(BuildContext context) {
    final local = session.exportedAt.toLocal();
    final time =
        '${local.day}/${local.month}/${local.year} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFE8E7FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF3525CD).withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.visibility_outlined, color: Color(0xFF3525CD), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Chế độ chỉ xem',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF3525CD),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Dữ liệu từ ${session.hostDisplayName} lúc $time. '
                  'Quét QR mới từ chủ để cập nhật.',
                  style: const TextStyle(
                    color: Color(0xFF464555),
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
