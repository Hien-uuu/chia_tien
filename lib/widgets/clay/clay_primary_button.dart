import 'package:chia_tien/theme/clay_tokens.dart';
import 'package:chia_tien/widgets/clay/clay_surface.dart';
import 'package:flutter/material.dart';

class ClayPrimaryButton extends StatelessWidget {
  const ClayPrimaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.loading = false,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool loading;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final clay = ClayTokens.of(context);
    final child = Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (loading)
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          else ...[
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );

    return ClaySurface(
      width: expanded ? double.infinity : null,
      borderRadius: BorderRadius.circular(16),
      gradient: clay.primaryGradient,
      onTap: loading ? null : onTap,
      child: child,
    );
  }
}
