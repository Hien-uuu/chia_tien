import 'package:chia_tien/theme/clay_tokens.dart';
import 'package:chia_tien/widgets/clay/clay_icon_button.dart';
import 'package:flutter/material.dart';

class ClaySectionHeader extends StatelessWidget {
  const ClaySectionHeader({
    super.key,
    required this.title,
    required this.onAdd,
    required this.onSeeAll,
  });

  final String title;
  final VoidCallback onAdd;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final clay = ClayTokens.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: clay.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
          ),
        ),
        ClayIconButton(
          icon: Icons.add_rounded,
          size: 28,
          iconSize: 18,
          color: clay.textPrimary,
          onTap: onAdd,
        ),
        const SizedBox(width: 12),
        InkWell(
          onTap: onSeeAll,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Text(
              'Xem tất cả',
              style: TextStyle(
                color: clay.primary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
